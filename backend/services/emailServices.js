import { BrevoClient } from '@getbrevo/brevo';

export const enviarCorreoTransaccional = async ({
    emailDestino,
    nombreDestino,
    asunto,
    htmlContent
}) => {
    const apiKey = process.env.BREVO_API_KEY;
    const emailRemitente = process.env.EMAIL_USER;

    if (!apiKey || !emailRemitente) {
        throw new Error('Falta configurar BREVO_API_KEY o EMAIL_USER');
    }

    const brevo = new BrevoClient({ apiKey });

    // Método compatible con el cliente moderno de Brevo
    return brevo.transactionalEmails.sendTransacEmail({
        subject: asunto,
        sender: {
            name: process.env.EMAIL_FROM_NAME || 'El Rincón de Adri',
            email: emailRemitente
        },
        to: [
            {
                email: emailDestino,
                name: nombreDestino
            }
        ],
        htmlContent
    });
};

export const enviarCodigoVerificacion = async (emailDestino, nombreDestino, codigo) => {
    try {
        const result = await enviarCorreoTransaccional({
            emailDestino,
            nombreDestino,
            asunto: 'Código de verificación - El Rincón de Adri',
            htmlContent: `
            <div style="font-family: Arial, sans-serif; max-width: 500px; margin: 0 auto; padding: 24px; border: 1px solid #f0e6e6; border-radius: 12px; background-color: #ffffff;">
                <h2 style="color: #B81418; text-align: center; margin-bottom: 8px;">El Rincón de Adri</h2>
                <h3 style="color: #B81418; text-align: center; margin-top: 0;">Verifica tu cuenta</h3>

                <p style="color: #555555; font-size: 15px;">Hola <strong>${nombreDestino}</strong>,</p>
                <p style="color: #555555; font-size: 15px;">Gracias por unirte a El Rincón de Adri. Usa el siguiente código de verificación de 6 dígitos para activar tu cuenta. Este código vencerá en <strong style="color: #B81418;">15 minutos</strong>:</p>

                <div style="text-align: center; margin: 30px 0;">
                    <span style="font-size: 32px; font-weight: bold; letter-spacing: 6px; color: #B81418; background: #FDF2F4; padding: 12px 24px; border-radius: 8px; border: 1px dashed #B81418; display: inline-block;">
                        ${codigo}
                    </span>
                </div>

                <p style="color: #888888; font-size: 12px; text-align: center; margin-top: 30px;">
                    Si no creaste una cuenta en El Rincón de Adri, puedes ignorar este correo.
                </p>
            </div>
            `
        });

        console.log('Correo enviado con éxito');
        return { exito: true, result };
    } catch (error) {
        console.error('Error enviando correo con Brevo:', error);
        return { exito: false, error };
    }
}
