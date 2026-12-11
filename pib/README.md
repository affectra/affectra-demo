# pib pilot

SBOMs for the software of [pib](https://pib.rocks), an open-source humanoid robot,
read from the container images its CI publishes, so Affectra can track its
vulnerabilities without a change in pib's repositories.

## What a pib release is

pib's software comes from two repositories,
[pib-rocks/pib-backend](https://github.com/pib-rocks/pib-backend) and
[pib-rocks/cerebra](https://github.com/pib-rocks/cerebra) (the web app). They share
one version and are released as a pair: the robot's updater only installs a tag that
both have published, and then pulls every image at that tag. So one release in
Affectra holds the SBOMs of all its images:

| Image on ghcr.io/pib-rocks | From |
|---|---|
| `cerebra` | cerebra |
| `pib-backend-<service>`, ten services such as `flask-app`, `ros-motors` and `ros-voice-assistant` | pib-backend |

Not covered: the Raspberry Pi OS under the containers, and the Home Assistant and
Matter server images the robot also runs, which pib takes at `:stable` rather than at
a version.

## How the SBOMs are made

[`sbom.sh`](sbom.sh) runs [trivy](https://trivy.dev) on each arm64 image at the tag
and writes one CycloneDX SBOM per image to `dist/pib/`. Nothing is built. Run it
locally (needs trivy):

```sh
pib/sbom.sh v0.7.19
```

## CI

[`pib.yml`](../.github/workflows/pib.yml) runs by hand for the latest release or any
tag (**Run workflow**, enter e.g. `v0.7.19`). The SBOMs are kept as artifacts. On pull
requests it only writes them.

To upload to Affectra, into product **pib**, version = the tag:

1. In Affectra, as an organization admin: **Trusted publishers**, trust this
   repository, restricted to the workflow `pib.yml`.
2. In this repository, set the variables `AFFECTRA_URL` (your instance) and
   `PIB_ORG` (the organization slug).

Without `PIB_ORG` the upload job is skipped. Running a release twice uploads its
SBOMs twice: trivy's files are not the same from run to run.
