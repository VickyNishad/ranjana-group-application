# Careers application form: EmailJS setup

The Careers page application form (`/career`) sends each application as one
email through [EmailJS](https://www.emailjs.com). Nothing is stored: there is
no database, backend, Firebase collection or browser storage for
applications.

Until the three IDs below are supplied at build time, the form shows
applicants "Online applications are not available yet" and never claims an
application was sent. Debug and preview builds also show a developer note
naming the missing settings.

## 1. Choose a plan that allows attachments

The CV (PDF) is sent as an email attachment. According to the EmailJS
pricing page, the **Free plan does not allow attachments** and limits each
request to 50 KB. Attachment limits per email are:

| Plan | Total attachment size |
|---|---|
| Free | none |
| Personal | 500 KB |
| Professional | 2 MB |
| Business | 30 MB |

The site accepts PDF CVs of up to **10 MB**. Base64 encoding makes the file
about a third larger (10 MB becomes about 13.4 MB), so **10 MB CVs need the
Business plan** (30 MB). EmailJS also recommends not exceeding 10 MB per
attachment, because some email services reject larger emails (Gmail accepts
up to 25 MB).

On a smaller plan, lower the limit with `EMAILJS_MAX_RESUME_KB` so applicants
are told the real limit up front instead of their application failing:
`350` for Personal, `1400` for Professional.

## 2. Add an email service

EmailJS dashboard → **Email Services** → **Add New Service** (e.g. Gmail),
connect the sending mailbox, and note the **Service ID**.

## 3. Create the email template

EmailJS dashboard → **Email Templates** → **Create New Template**.

* **To Email:** `vickynishad07@gmail.com`
  (the recipient lives here, not in the website code)
* **Reply To:** `{{reply_to}}` (replies go to the applicant)
* **Subject:** `Job application: {{position}} – {{full_name}}`
* **Content** (example):

  ```
  New job application from the Ranjana Group website.

  Position applied for: {{position}}
  Job reference: {{job_slug}}

  Full name: {{full_name}}
  Email: {{email}}
  Mobile: {{mobile}}
  Current location: {{current_location}}
  Total experience: {{total_experience}}

  Cover note:
  {{cover_note}}

  CV attached: {{resume_filename}} ({{resume_size}})
  ```

  Do **not** put `{{resume}}` in the subject or content: it is the Base64 file
  data for the attachment.

* **Attachments** tab → **Add Attachment** → **Variable Attachment**:
  * Parameter name: `resume`
  * Filename: `{{resume_filename}}`
  * Content type: `PDF`

Save, and note the **Template ID**.

### Template parameters sent by the website

| Parameter | Content |
|---|---|
| `position` | Job title, or `General Application` |
| `job_slug` | Opening id (empty for a general application) |
| `full_name`, `email`, `reply_to`, `mobile` | Applicant details (`reply_to` = `email`) |
| `current_location`, `total_experience`, `cover_note` | Optional; `Not provided` when left empty |
| `resume_filename`, `resume_size` | Name and size of the attached PDF |
| `resume` | `data:application/pdf;base64,…` for the Variable Attachment |

## 4. Note the Public Key and protect the account

EmailJS dashboard → **Account** → **General** → **Public Key**.

* The Public Key is meant to be used in browsers. **Never** use the Private
  Key (access token) or any SMTP password in the website: everything in the
  site's code is visible to visitors.
* Under **Account → Security**, add the production domain to the allowed
  origins (domain whitelist) once it is known, so other sites cannot use
  your quota. The production domain has not been provided yet.
* Consider enabling EmailJS's own rate limiting / CAPTCHA options in the
  dashboard for extra spam protection.

## 5. Build with the IDs

PowerShell:

```powershell
$env:EMAILJS_SERVICE_ID = 'service_xxxxxxx'
$env:EMAILJS_TEMPLATE_ID = 'template_xxxxxxx'
$env:EMAILJS_PUBLIC_KEY = 'xxxxxxxxxxxxxxxxx'
# optional: $env:EMAILJS_MAX_RESUME_KB = '1400'
./hosting/firebase/build.ps1
```

Bash: `EMAILJS_SERVICE_ID=... EMAILJS_TEMPLATE_ID=... EMAILJS_PUBLIC_KEY=... hosting/firebase/build.sh`

Local run: `flutter run -d chrome --dart-define=EMAILJS_SERVICE_ID=... --dart-define=EMAILJS_TEMPLATE_ID=... --dart-define=EMAILJS_PUBLIC_KEY=...`

The hosting Content-Security-Policy (`hosting/firebase/firebase.json`) already
allows `connect-src https://api.emailjs.com`.

## 6. Test before relying on it

1. Submit a test application with a small PDF.
2. Confirm the email arrives at vickynishad07@gmail.com **with the PDF
   attached** and opening correctly.
3. Try a PDF near the size limit to confirm the plan accepts it.

The form only shows "Application sent" after EmailJS answers with HTTP 200.
If EmailJS rejects a request (plan limits, template errors, quota), the
applicant sees an error with a retry option and their details stay filled
in; the technical reason is written to the browser console.

## Spam protection (limits)

The form validates every field, includes a hidden "honeypot" field that
people never see (submissions that fill it are refused), allows one
successful application per minute per browser session, and EmailJS itself
limits requests to 1 per second. These measures reduce but **do not fully
prevent** spam. The EmailJS domain whitelist (step 4) is the most important
additional protection.

## Publishing job openings

Add openings to `publishedJobOpenings` in
`lib/features/careers/data/job_openings.dart`, using only details confirmed by
the company. Unknown fields can be left out and are then not shown. The
`sampleJobOpenings` list there is for local development only: those entries
are labelled SAMPLE and are never included in production builds.
