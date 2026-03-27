FROM alpine AS builder

ARG VERSION=1.0

RUN apk add --no-cache bash

RUN echo '#!/bin/sh' > /generate.sh && \
    echo 'IP=$(hostname -i)' >> /generate.sh && \
    echo 'HOST=$(hostname)' >> /generate.sh && \
    echo 'cat <<EOF > /usr/share/nginx/html/index.html' >> /generate.sh && \
    echo '<html><body>' >> /generate.sh && \
    echo "<h1>Wersja: $VERSION</h1>" >> /generate.sh && \
    echo '<p>Hostname: '"$HOST"'</p>' >> /generate.sh && \
    echo '<p>IP: '"$IP"'</p>' >> /generate.sh && \
    echo '</body></html>' >> /generate.sh && \
    echo 'EOF' >> /generate.sh && \
    chmod +x /generate.sh

FROM scratch AS intermediate
COPY --from=builder /generate.sh /generate.sh

FROM nginx:latest

RUN rm -f /usr/share/nginx/html/index.html

COPY --from=intermediate /generate.sh /generate.sh

RUN apt-get update && apt-get install -y bash curl

CMD ["/bin/bash", "-c", "/generate.sh && nginx -g 'daemon off;'"]

HEALTHCHECK --interval=30s --timeout=5s \
  CMD curl -f http://localhost || exit 1