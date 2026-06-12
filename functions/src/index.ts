import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { Resend } from "resend";

const resend = new Resend("re_XKC9d61U_KRpsdPFiqbrjh7g8jcDJTGsz");

export const sendTicketEmail = onDocumentCreated(
  "tickets/{ticketId}",
  async (event) => {
    const ticketData = event.data?.data();
    if (!ticketData) return;

    const { userEmail, eventTitle, qrCode, ticketType, quantity, totalPrice } =
      ticketData;

    await resend.emails.send({
      from: "EventSpace <no-reply@eventspace.id>",
      to: userEmail,
      subject: `E-Ticket Anda untuk ${eventTitle}`,
      html: `
        <div style="font-family:Arial,sans-serif;max-width:600px;margin:auto">
          <h1 style="color:#D4AF37">Terima Kasih Telah Membeli Tiket!</h1>
          <p><strong>Event:</strong> ${eventTitle}</p>
          <p><strong>Jenis Tiket:</strong> ${ticketType} x ${quantity}</p>
          <p><strong>Total:</strong> Rp ${totalPrice}</p>
          <p><strong>Kode Tiket:</strong> ${qrCode}</p>
          <p style="margin-top:20px">Tunjukkan QR Code ini saat masuk:</p>
          <img src="https://api.qrserver.com/v1/create-qr-code/?size=300x300&data=${qrCode}"
               style="border:1px solid #ddd;padding:10px" />
          <p style="margin-top:30px;font-size:12px;color:#666">
            EventSpace - Premium Event Platform
          </p>
        </div>
      `,
    });
  },
);
