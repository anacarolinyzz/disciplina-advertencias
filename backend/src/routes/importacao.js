
const express = require('express');
const multer = require('multer');
const ExcelJS = require('exceljs');

const pool = require('../config/database');
const autenticar = require('../middleware/autenticar');

const router = express.Router();

const upload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 5 * 1024 * 1024
  },
  fileFilter: (req, file, callback) => {
    const nome = file.originalname.toLowerCase();

    if (nome.endsWith('.xlsx')) {
      callback(null, true);
    } else {
      callback(new Error('Envie um arquivo Excel no formato .xlsx'));
    }
  }
});

// Converte valores das células para texto.
function lerCelula(valor) {
  if (valor === null || valor === undefined) {
    return '';
  }

  if (typeof valor === 'object') {
    if (valor.text) {
      return String(valor.text).trim();
    }

    if (valor.richText) {
      return valor.richText
        .map(item => item.text)
        .join('')
        .trim();
    }

    if (valor.result !== undefined) {
      return String(valor.result).trim();
    }
  }

  return String(valor).trim();
}

// Padroniza cabeçalhos, retirando acentos, espaços e símbolos.
function normalizarTexto(texto) {
  return String(texto)
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]/g, '');
}

// Identifica o curso pelo nome completo recebido no Excel.
function identificarCurso(nomeCurso) {
  const texto = normalizarTexto(nomeCurso);

  if (texto.includes('informatica')) {
    return 'Informática';
  }

  if (texto.includes('administracao')) {
    return 'Administração';
  }

  if (texto.includes('agropecuaria')) {
    return 'Agropecuária';
  }

  if (texto.includes('mineracao')) {
    return 'Mineração';
  }

  return null;
}

// Interpreta o período no formato 2025.1 ou 2025.2.
function interpretarPeriodo(valor) {
  const texto = String(valor).trim().replace(',', '.');
  const correspondencia = texto.match(/^(\d{4})\.[12]$/);

  if (!correspondencia) {
    return null;
  }

  return {
    periodo: texto,
    ano: Number(correspondencia[1])
  };
}

// POST /importacao/alunos
router.post(
  '/alunos',
  autenticar,
  upload.single('arquivo'),
  async (req, res) => {
    let conexao;
    let transacaoIniciada = false;

    try {
      if (!req.file) {
        return res.status(400).json({
          mensagem: 'Nenhum arquivo foi enviado.'
        });
      }

      const workbook = new ExcelJS.Workbook();

      await workbook.xlsx.load(req.file.buffer);

      const planilha =
        workbook.getWorksheet('Planilha1') ||
        workbook.getWorksheet('Alunos');

      if (!planilha) {
        return res.status(400).json({
          mensagem: 'A planilha precisa ter uma aba chamada Planilha1 ou Alunos.'
        });
      }

      // Lê e normaliza os cabeçalhos.
      const cabecalho = planilha.getRow(1).values
        .slice(1)
        .map(valor => normalizarTexto(lerCelula(valor)));

      const colunasObrigatorias = [
        'nome',
        'matricula',
        'curso',
        'anoperiodoletivo'
      ];

      const colunasValidas = colunasObrigatorias.every(
        coluna => cabecalho.includes(coluna)
      );

      if (!colunasValidas) {
        return res.status(400).json({
          mensagem: 'As colunas da planilha não correspondem ao modelo esperado.',
          colunasEsperadas: [
            'Nome',
            'Matrícula',
            'Curso',
            'Ano/Periodo Letivo'
          ],
          colunasEncontradas: cabecalho
        });
      }

      const indice = {};

      cabecalho.forEach((coluna, posicao) => {
        indice[coluna] = posicao + 1;
      });

      const alunos = [];
      const matriculas = new Set();
      const erros = [];

      // Lê os alunos da planilha.
      for (let numero = 2; numero <= planilha.rowCount; numero++) {
        const linha = planilha.getRow(numero);

        const nome = lerCelula(
          linha.getCell(indice.nome).value
        );

        const matricula = lerCelula(
          linha.getCell(indice.matricula).value
        );

        const cursoOriginal = lerCelula(
          linha.getCell(indice.curso).value
        );

        const periodoOriginal = lerCelula(
          linha.getCell(indice.anoperiodoletivo).value
        );

        // Ignora linhas completamente vazias.
        if (!nome && !matricula && !cursoOriginal && !periodoOriginal) {
          continue;
        }

        if (!nome || !matricula || !cursoOriginal || !periodoOriginal) {
          erros.push(
            `Linha ${numero}: existem dados obrigatórios ausentes.`
          );
          continue;
        }

        const curso = identificarCurso(cursoOriginal);

        if (!curso) {
          erros.push(
            `Linha ${numero}: não foi possível identificar o curso "${cursoOriginal}".`
          );
          continue;
        }

        const periodo = interpretarPeriodo(periodoOriginal);

        if (!periodo) {
          erros.push(
            `Linha ${numero}: período letivo "${periodoOriginal}" inválido. Use o formato 2025.1 ou 2025.2.`
          );
          continue;
        }

        if (matriculas.has(matricula)) {
          erros.push(
            `Linha ${numero}: matrícula ${matricula} está repetida na planilha.`
          );
          continue;
        }

        matriculas.add(matricula);

        alunos.push({
          nome,
          matricula,
          curso,
          periodo: periodo.periodo,
          anoLetivo: periodo.ano
        });
      }

      if (erros.length > 0) {
        return res.status(400).json({
          mensagem: 'A planilha contém erros. Corrija-os antes de importar.',
          erros
        });
      }

      if (alunos.length === 0) {
        return res.status(400).json({
          mensagem: 'A planilha não contém alunos para importar.'
        });
      }

      conexao = await pool.getConnection();

      await conexao.beginTransaction();
      transacaoIniciada = true;

      let novos = 0;
      let atualizados = 0;

      for (const aluno of alunos) {
        // Localiza o curso.
        const [cursos] = await conexao.execute(
          'SELECT idCurso FROM curso WHERE nome = ?',
          [aluno.curso]
        );

        let idCurso;

        if (cursos.length > 0) {
          idCurso = cursos[0].idCurso;
        } else {
          const [resultadoCurso] = await conexao.execute(
            'INSERT INTO curso (nome) VALUES (?)',
            [aluno.curso]
          );

          idCurso = resultadoCurso.insertId;
        }

        // Localiza ou cria o período letivo na tabela turma.
        // nome = período (ex.: 2025.1)
        // anoLetivo = ano (ex.: 2025)
        const [periodos] = await conexao.execute(
          `SELECT idTurma FROM turma
           WHERE nome = ? AND anoLetivo = ? AND idCurso = ?`,
          [aluno.periodo, aluno.anoLetivo, idCurso]
        );

        let idTurma;

        if (periodos.length > 0) {
          idTurma = periodos[0].idTurma;
        } else {
          const [resultadoPeriodo] = await conexao.execute(
            `INSERT INTO turma (nome, anoLetivo, idCurso)
             VALUES (?, ?, ?)`,
            [aluno.periodo, aluno.anoLetivo, idCurso]
          );

          idTurma = resultadoPeriodo.insertId;
        }

        // Verifica se o aluno já existe.
        const [existentes] = await conexao.execute(
          'SELECT matricula FROM aluno WHERE matricula = ?',
          [aluno.matricula]
        );

        if (existentes.length > 0) {
          // Atualiza sem alterar o status ativo/inativo.
          await conexao.execute(
            `UPDATE aluno
             SET nome = ?, idTUrma = ?
             WHERE matricula = ?`,
            [aluno.nome, idTurma, aluno.matricula]
          );

          atualizados++;
        } else {
          // Novos alunos começam ativos.
          await conexao.execute(
            `INSERT INTO aluno (matricula, nome, idTUrma, ativo)
             VALUES (?, ?, ?, 1)`,
            [aluno.matricula, aluno.nome, idTurma]
          );

          novos++;
        }
      }

      await conexao.commit();
      transacaoIniciada = false;

      return res.json({
        mensagem: 'Importação realizada com sucesso!',
        totalLidos: alunos.length,
        novos,
        atualizados
      });

    } catch (erro) {
      console.error('ERRO COMPLETO NA IMPORTAÇÃO:');
      console.error(erro.stack || erro);

      if (conexao && transacaoIniciada) {
        await conexao.rollback();
      }

      return res.status(500).json({
        mensagem: 'Não foi possível importar a planilha.',
        erro: erro.message
      });

    } finally {
      if (conexao) {
        conexao.release();
      }
    }
  }
);

module.exports = router;
