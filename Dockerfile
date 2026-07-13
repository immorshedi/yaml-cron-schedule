FROM debian:bookworm-slim

LABEL maintainer="morshedi"

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    cron \
    bash \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

ARG YQ_VERSION=4.40.5
RUN curl -fsSL "https://github.com/mikefarah/yq/releases/download/v${YQ_VERSION}/yq_linux_amd64" \
      -o /usr/local/bin/yq \
    && chmod +x /usr/local/bin/yq \
    && yq --version

WORKDIR /app

COPY . .

RUN chmod +x entrypoint.sh generate-crontab.sh scripts/run-job.sh \
    && find jobs -name "run.sh" -exec chmod +x {} \; \
    && mkdir -p logs crontab

EXPOSE 9090

ENTRYPOINT ["/app/entrypoint.sh"]
