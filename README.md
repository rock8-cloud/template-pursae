# Pursae on Rock8Cloud

Run [Pursae](https://github.com/pursae/pursae), WordPress rewritten in Go, on
[Rock8Cloud](https://rock8.cloud) with a managed PostgreSQL database and S3 media
storage. One click creates the site, the database and the bucket and wires them together.

[![Deploy on Rock8Cloud](https://img.shields.io/badge/Deploy%20on-Rock8Cloud-06b6d4?style=for-the-badge)](https://app.rock8.cloud/login?redirect=%2Fnew-deployment%3Fblueprint%3Dpursae%26utm_source%3Dgithub%26utm_medium%3Dreadme%26utm_campaign%3Dblueprint)

This repository is a thin deploy wrapper. Pursae itself is built and maintained by the
[Pursae project](https://github.com/pursae/pursae) ([pursae.com](https://pursae.com)).
The `Dockerfile` downloads an official release binary and checks it against the release checksums.

| Layer    | What runs                                                                                       |
| -------- | ----------------------------------------------------------------------------------------------- |
| CMS      | [Pursae](https://github.com/pursae/pursae) release binary, pinned with `PURSAE_VERSION`          |
| Database | Managed PostgreSQL, via `DATABASE_URL`                                                          |
| Media    | Managed S3 bucket, through the built-in Pursae CDN plugin                                       |
| Deploy   | [Rock8Cloud](https://rock8.cloud), one Dockerfile service on port 8080                           |

## What is in here

- `Dockerfile` installs the Pursae release binary on Alpine and runs it as a non-root user.
- `entrypoint.sh` turns the `S3_*` variables into the Pursae CDN settings and activates the
  CDN plugin once the site is installed, so uploads go to the bucket.

## First run

1. Deploy with the button above.
2. Open the runtime logs of the service. Pursae prints the installer link.
3. Open `/wp-admin/install?token=<PURSAE_SETUP_TOKEN>` on your site URL. The token is in the
   service variables.
4. Pick a site title and your admin login.

## Environment variables

Rock8Cloud sets all of these when you deploy the blueprint.

| Variable              | Purpose                                                      |
| --------------------- | ------------------------------------------------------------ |
| `DATABASE_URL`        | PostgreSQL connection URL                                    |
| `PURSAE_SITE_URL`     | Public URL of the site                                       |
| `PURSAE_SETUP_TOKEN`  | Locks the installer until you pass this token                |
| `PURSAE_SECRET`       | Secret key of the site                                       |
| `S3_ENDPOINT`, `S3_BUCKET`, `S3_REGION`, `S3_FORCE_PATH_STYLE`, `S3_ACCESS_KEY`, `S3_SECRET_KEY` | Media bucket |

For email (password resets, notifications) add `PURSAE_SMTP_HOST`, `PURSAE_SMTP_USER`,
`PURSAE_SMTP_PASS` and `PURSAE_MAIL_FROM` on the service.

## Updating Pursae

The container disk is reset on every deploy, so the Pursae Hub is off (`PURSAE_HUB=off`) and
the dashboard has no one-click core update. To update, change `PURSAE_VERSION` in the
`Dockerfile` to a newer [release](https://github.com/pursae/pursae/releases) and push.

## Run it locally

```sh
docker build -t pursae-site .
docker run --rm -p 8080:8080 \
  -e DATABASE_URL='postgres://user:pass@host.docker.internal:5432/pursae' \
  -e PURSAE_SITE_URL=http://localhost:8080 \
  -e PURSAE_SETUP_TOKEN=local-setup \
  -e PURSAE_SECRET=change-me \
  pursae-site
```

Without the `S3_*` variables, uploads stay on the container disk.

## Credits and license

Pursae is created by the [Pursae project](https://github.com/pursae/pursae) and licensed under
GPL-2.0-or-later. Questions about Pursae itself belong in its
[issue tracker](https://github.com/pursae/pursae/issues). This wrapper only adds the files
needed to deploy it on Rock8Cloud.
