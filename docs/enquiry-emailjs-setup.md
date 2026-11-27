# Enquiry form: EmailJS setup

The "Enquiry / Get a Quote" form (Contact page, homepage, floating
"Enquiry / Get a Quote" dialog) sends each request as one email through
[EmailJS](https://www.emailjs.com). Nothing is stored: no database, backend
or browser storage.

## Configuration (`lib/core/constants/emailjs_config.dart`)

| Setting | Value | Build define to override |
|---|---|---|
| Service ID | `service_imutji8` | `EMAILJS_SERVICE_ID` |
| Public Key | `KiYLzHpKx76rKb9gs` | `EMAILJS_PUBLIC_KEY` |
| Request a Quote template | `template_opolzjl` | `EMAILJS_QUOTE_TEMPLATE_ID` |
| General Enquiry template | `template_gmblfab` | `EMAILJS_ENQUIRY_TEMPLATE_ID` |

Each request type uses its own template; they are never mixed. If a
template ID is ever emptied, that request type falls back to opening the
visitor's email app (message ready to send to info@rgoipl.com).

The HTML designs for both templates are in `docs/emailjs-templates/`
(paste into the template's Content in code/HTML mode).

The Public Key is meant for browsers. Never put the EmailJS Private Key
(access token) or any SMTP password in the website.

## Template variables sent

| Variable | Form field | General Enquiry | Request a Quote |
|---|---|---|---|
| `from_name` | Full Name | yes | yes |
| `company_name` | Company Name (optional) | yes | yes |
| `from_email` | Email Address | yes | yes |
| `mobile_number` | Mobile Number | yes | yes |
| `product_name` | Product of Interest | yes | yes |
| `message` | Message / Requirements | yes | yes (optional) |
| `quantity` | Required Quantity | – | yes |
| `unit` | Unit of Measurement (MT / KG / Litres) | – | yes |
| `delivery_location` | Delivery Location | – | yes |

Optional fields left empty are sent as `Not provided`. Set the template's
**Reply To** to `{{from_email}}` so replies go to the visitor.

## Behaviour

* "Thank you! Your request has been sent" appears only after EmailJS
  answers HTTP 200.
* On failure the visitor sees an error (connection problem, or a general
  "could not be sent" with the email address), the form stays filled in,
  and they can try again.
* The submit button is disabled with a spinner while sending, so a request
  cannot be sent twice.
* Visitor details are never written to the browser console; only the
  EmailJS status and error text are.

## Recommended in the EmailJS dashboard

* **Account → Security:** restrict the allowed domains to the website's
  domain(s) (e.g. ranjana-group.web.app), so others cannot use the quota.
* Check the monthly email limit of the plan.
