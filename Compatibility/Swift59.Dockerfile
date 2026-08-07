FROM swift:5.9

RUN apt-get update \
    && apt-get install --yes --no-install-recommends libsqlite3-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
