# Scheduling interval runs

The images in this repository are single-run (one-time) tools: the container starts, does its work, and exits. To run them on an interval, schedule the container itself. Examples below use the `essentia-to-metadata` image; substitute any other image from the root README.

## Host cron

Re-tag a music library every night at 03:00:

```cron
0 3 * * * docker run --rm -v /srv/music:/music -e AUTO=true ghcr.io/manuel-rw/docker-repacks/essentia-to-metadata:latest >> /var/log/essentia-tagger.log 2>&1
```

## systemd timer

Create `/etc/systemd/system/essentia-tagger.service` running the same `docker run` command, plus `/etc/systemd/system/essentia-tagger.timer` with:

```ini
[Unit]
Description=Run essentia-to-metadata daily

[Timer]
OnCalendar=*-*-* 03:00:00
Persistent=true

[Install]
WantedBy=timers.target
```

Then `systemctl enable --now essentia-tagger.timer`.

## Docker-only loop

Run every 24 h inside one long-lived container:

```bash
docker run -d --name essentia-tagger \
  -v /srv/music:/music \
  --entrypoint sh ghcr.io/manuel-rw/docker-repacks/essentia-to-metadata:latest \
  -c 'while true; do /usr/local/bin/entrypoint.sh; sleep 86400; done'
```

## Kubernetes CronJob

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: essentia-tagger
spec:
  schedule: "0 3 * * *"
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
            - name: tagger
              image: ghcr.io/manuel-rw/docker-repacks/essentia-to-metadata:latest
              env:
                - { name: AUTO, value: "true" }
              volumeMounts:
                - { name: music, mountPath: /music }
          volumes:
            - name: music
              hostPath: { path: /srv/music }
```
