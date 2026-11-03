import { BrevoClient } from '@getbrevo/brevo';

const isValidEmail = (email) =>
    typeof email === 'string' &&
    /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim());

export class EmailDeliveryError extends Error {
    constructor(message, statusCode = 502) {
        super(message);
        this.name = 'EmailDeliveryError';
        this.statusCode = statusCode;
    }
}

export const enviarCorreoTransaccional = async ({
    emailDestino,
    nombreDestino,
    asunto,
    htmlContent
}) => {
    const apiKey = process.env.BREVO_API_KEY?.trim();
    const remitenteConfigurado = process.env.EMAIL_FROM_USER?.trim();
    const emailRemitente = isValidEmail(remitenteConfigurado)
        ? remitenteConfigurado
        : process.env.EMAIL_USER?.trim();

    if (!apiKey || !isValidEmail(emailRemitente)) {
        throw new EmailDeliveryError(
            'El envío de correo no está configurado. Revisa BREVO_API_KEY y el remitente EMAIL_FROM_USER o EMAIL_USER.',
            500
        );
    }

    if (remitenteConfigurado && !isValidEmail(remitenteConfigurado)) {
        console.warn(
            'EMAIL_FROM_USER no tiene un formato de correo válido; se usará EMAIL_USER como remitente.'
        );
    }

    const brevo = new BrevoClient({ apiKey });

    try {
        return await brevo.transactionalEmails.sendTransacEmail({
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
    } catch (error) {
        const statusCode = Number(error?.statusCode ?? error?.response?.status);
        const providerMessage = error instanceof Error
            ? error.message
            : 'Error desconocido';
        const safeProviderMessage = [apiKey, emailDestino, emailRemitente]
            .filter(Boolean)
            .reduce(
                (message, sensitiveValue) =>
                    message.split(sensitiveValue).join('[redacted]'),
                providerMessage
            );

        console.error('Brevo rechazó o no pudo procesar el correo:', {
            statusCode: Number.isInteger(statusCode) ? statusCode : undefined,
            message: safeProviderMessage
        });

        const message = statusCode === 401 || statusCode === 403
            ? 'Brevo rechazó el envío. Verifica que la API key esté activa y que el remitente esté verificado en Brevo.'
            : 'No se pudo enviar el correo mediante Brevo. Verifica la configuración del remitente y vuelve a intentarlo.';

        throw new EmailDeliveryError(message);
    }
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
