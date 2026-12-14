# snapserver and snapclient containerized

[Snapcast](https://github.com/badaix/snapcast) server and client container images and Kubernetes manifest

## Development

To list the supported targets, run `make help`.

### Prerequisites

* git
* make
* [docker 20+](https://docs.docker.com/engine/install/)
* [kubectl](https://kubernetes.io/docs/tasks/tools/#kubectl)

### Build the application
To build the application container image using [skaffold](https://skaffold.dev), run:
```sh
make image
```

### Deploy the application
To deploy the application using [skaffold](https://skaffold.dev), run:
```sh
make deploy
```
To deploy the application in debug mode (debug ports forwarded), stream its logs and redeploy on source code changes automatically, run:
```sh
make debug
```

To undeploy the application, run:
```sh
make undeploy
```

### Apply blueprint updates
To apply blueprint updates to the application codebase, update the [kpt](https://kpt.dev/) package:
1. Before updating the package, make sure you don't have uncommitted changes in order to be able to distinguish package update changes from others.
2. Call `make blueprint-update` or rather [`kpt pkg update`](https://kpt.dev/reference/cli/pkg/update/) and [`kpt fn render`](https://kpt.dev/reference/cli/fn/render/) (applies the configuration within [`setters.yaml`](./setters.yaml) to the manifests and `skaffold.yaml`).
3. Before committing the changes, review them carefully and make manual changes if necessary.

TL;DR: [Variant Constructor Pattern](https://kpt.dev/guides/variant-constructor-pattern)

## Run with systemd

To run the Snapcast client outside Kubernetes, e.g. on a Raspberry Pi, a systemd unit is provided that starts the container via the docker/podman CLI.
It outputs to the sound card via ALSA:

```sh
make install-snapclient-systemd-system-service
```

Adjust `/etc/snapclient.env` afterwards - it holds the container CLI, the image, the snapserver address and further `docker run` arguments - and restart the service.
The logs are written to the journal:
`journalctl -fu snapclient.service`.

The unit works with docker and with rootful podman - set `CONTAINER_RUNTIME=podman` in `/etc/snapclient.env` there.
For rootless podman there is a user unit that talks to PipeWire's PulseAudio socket instead of the sound card, so other applications such as a browser can play audio at the same time:

```sh
make install-snapclient-systemd-user-service
```

The target enables lingering, which makes logind start the user manager at boot, so the client comes up without anyone logging in and keeps running when `graphical.target` is started later.
It runs the container as uid 0, which inside a rootless container is the calling user, so that the PulseAudio socket and cookie in the user's runtime directory stay accessible.

Two requirements for audio on a headless boot:

* the user has to be in the `audio` group, because the `/dev/snd` ACLs are otherwise only granted to an active login session: `sudo usermod -aG audio $USER && sudo systemctl restart user@$(id -u).service` - the group is only picked up when the user manager restarts
* start the graphical session as the same user, otherwise its PipeWire instance competes with the lingering one for the sound card

## Release

The release process is driven by [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0-beta.4/), letting the CI pipeline generate a version and publish a release depending on the [commit messages](https://semantic-release.gitbook.io/semantic-release/#commit-message-format) on the `main` branch.
