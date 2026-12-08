
require('dotenv').config();

const {
  enviarCodigoRecuperacao,
  verificarConexaoEmail,
} = require('./src/config/email');

async function testar() {
  try {
    console.log('Verificando conexão com o Gmail...');

    await verificarConexaoEmail();

    console.log('Conexão estabelecida!');

    await enviarCodigoRecuperacao(
      process.argv[2],
      '123456'
    );

    console.log('E-mail enviado com sucesso!');
  } catch (erro) {
    console.error('Erro ao enviar e-mail:', erro);
  }
}

testar();
