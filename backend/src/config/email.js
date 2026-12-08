
const { Resend } = require('resend');

const resend = new Resend(process.env.RESEND_API_KEY);

async function enviarCodigoRecuperacao(destinatario, codigo) {
  const { data, error } = await resend.emails.send({
    from: 'Adver - Sistema de Disciplina <onboarding@resend.dev>',
    to: destinatario,
    subject: 'Código de recuperação de senha - Adver',

    text: `Seu código de recuperação é: ${codigo}. Ele é válido por 10 minutos.`,

    html: `
      <div style="font-family: Arial, sans-serif;">
        <h2>Adver - Recuperação de senha</h2>
        <p>Você solicitou a recuperação de sua senha.</p>
        <p>Seu código de verificação é:</p>
        <h1 style="letter-spacing: 5px;">${codigo}</h1>
        <p>Este código é válido por 10 minutos.</p>
        <p>Se você não solicitou essa recuperação, ignore este e-mail.</p>
      </div>
    `,
  });

  if (error) {
    console.error('Erro ao enviar e-mail:', error);
    throw new Error('Não foi possível enviar o e-mail de recuperação.');
  }

  return data;
}

async function verificarConexaoEmail() {
  if (!process.env.RESEND_API_KEY) {
    throw new Error('A chave da API do Resend não foi configurada.');
  }

  return true;
}

module.exports = {
  enviarCodigoRecuperacao,
  verificarConexaoEmail,
};
