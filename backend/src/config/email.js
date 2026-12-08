
const nodemailer = require('nodemailer');

const transporter = nodemailer.createTransport({
  host: process.env.EMAIL_HOST,
  port: Number(process.env.EMAIL_PORT),
  secure: Number(process.env.EMAIL_PORT) === 465,
  auth: {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_PASS,
  },
});

async function enviarCodigoRecuperacao(destinatario, codigo) {
  return await transporter.sendMail({
    from: `"Adver - Sistema de Disciplina" <${process.env.EMAIL_USER}>`,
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
}

async function verificarConexaoEmail() {
  return await transporter.verify();
}

module.exports = {
  enviarCodigoRecuperacao,
  verificarConexaoEmail,
};
