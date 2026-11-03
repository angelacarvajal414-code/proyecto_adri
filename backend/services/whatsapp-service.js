const WHATSAPP_API_VERSION = "v18.0";

export const enviarNotificacionRetraso = async ({
    adminPhoneNumber,
    userName,
    orderId,
    reason
}) => {
    const phoneId = process.env.WHATSAPP_PHONE_ID;
    const accessToken = process.env.WHATSAPP_ACCESS_TOKEN;

    if (!phoneId || !accessToken || !adminPhoneNumber) {
        throw new Error(
            "Falta configurar WHATSAPP_PHONE_ID, WHATSAPP_ACCESS_TOKEN o ADMIN_PHONE_NUMBER"
        );
    }

    const response = await fetch(
        `https://graph.facebook.com/${WHATSAPP_API_VERSION}/${phoneId}/messages`,
        {
            method: "POST",
            headers: {
                Authorization: `Bearer ${accessToken}`,
                "Content-Type": "application/json"
            },
            body: JSON.stringify({
                messaging_product: "whatsapp",
                recipient_type: "individual",
                to: adminPhoneNumber,
                type: "template",
                template: {
                    name: "notificacion_retraso",
                    language: { code: "es" },
                    components: [
                        {
                            type: "body",
                            parameters: [
                                { type: "text", text: userName },
                                { type: "text", text: String(orderId) },
                                { type: "text", text: reason }
                            ]
                        }
                    ]
                }
            })
        }
    );

    if (!response.ok) {
        const responseBody = await response.text();
        throw new Error(
            `Meta Graph API respondió con HTTP ${response.status}: ${responseBody}`
        );
    }

    return response.json();
};
