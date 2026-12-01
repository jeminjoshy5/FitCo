<?php
// ---------------------------------------------------------------------
// FITCO — shared email helper (PHPMailer + Gmail SMTP)
// ---------------------------------------------------------------------
// fitco_send_mail($to, $toName, $subject, $htmlBody) -> true | error string
// Never throws: a mail failure must not break the page that triggered it.
// SMTP account is the same one used by the OTP pages.
// ---------------------------------------------------------------------
require_once __DIR__ . '/../../vendor/autoload.php';

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception as MailException;

if (!function_exists('fitco_send_mail')) {

function fitco_send_mail($to, $toName, $subject, $htmlBody)
{
    $mail = new PHPMailer(true);
    try {
        $mail->isSMTP();
        $mail->Host       = 'smtp.gmail.com';
        $mail->SMTPAuth   = true;
        $mail->Username   = 'fitnwellnesscentre@gmail.com';
        $mail->Password   = 'tvyu ozff aqeu ttpe';
        $mail->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
        $mail->Port       = 587;
        $mail->Timeout    = 12;            // don't hang the page if offline
        $mail->CharSet    = 'UTF-8';

        $mail->setFrom('fitnwellnesscentre@gmail.com', 'FITCO');
        $mail->addAddress($to, $toName);
        $mail->isHTML(true);
        $mail->Subject = $subject;
        $mail->Body    = fitco_mail_layout($subject, $htmlBody);
        $mail->AltBody = trim(html_entity_decode(strip_tags(str_replace(['<br>', '<br/>', '</p>', '</tr>'], "\n", $htmlBody))));
        $mail->send();
        return true;
    } catch (MailException $e) {
        return 'Mailer Error: ' . $mail->ErrorInfo;
    } catch (\Throwable $e) {
        return 'Mailer Error: ' . $e->getMessage();
    }
}

/** Simple, email-client-safe wrapper (inline styles only). */
function fitco_mail_layout($title, $inner)
{
    $t = htmlspecialchars($title);
    return '<div style="background:#fafaf8;padding:24px 12px;font-family:Arial,Helvetica,sans-serif;color:#17140f;">'
         . '<div style="max-width:520px;margin:0 auto;background:#ffffff;border:1px solid #e6e4dc;border-radius:12px;padding:28px;">'
         . '<div style="font-weight:bold;letter-spacing:2px;font-size:13px;margin-bottom:18px;">FITCO</div>'
         . '<h2 style="font-size:18px;margin:0 0 14px;">' . $t . '</h2>'
         . '<div style="font-size:14px;line-height:1.6;">' . $inner . '</div>'
         . '<p style="font-size:12px;color:#726d5e;margin-top:26px;">This is an automated message from FITCO. Please do not reply.</p>'
         . '</div></div>';
}

/** Two-column details table for emails. $rows = ['Label' => 'value', ...] (values are escaped). */
function fitco_mail_table(array $rows)
{
    $html = '<table style="border-collapse:collapse;width:100%;margin:12px 0;font-size:13.5px;">';
    foreach ($rows as $k => $v) {
        $html .= '<tr><td style="padding:6px 10px 6px 0;color:#726d5e;white-space:nowrap;vertical-align:top;">' . htmlspecialchars($k)
               . '</td><td style="padding:6px 0;font-weight:bold;">' . htmlspecialchars((string) $v) . '</td></tr>';
    }
    return $html . '</table>';
}

}
