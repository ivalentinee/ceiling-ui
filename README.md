# Ceiling UI

- [Exploitation docs](/exploitation/EXPLOITATION.md)

## Build a release
Using docker-compose:
```shell
docker-compose run --rm web bash -c "MIX_ENV=prod NODE_ENV=production mix assets.deploy && MIX_ENV=prod mix release ceiling_ui && tar -C "./_build/prod/rel/${RELEASE_NAME}" -cf release.tar ./"
```

Using just docker:
```shell
docker build -t ceiling_ui_release .
docker run --rm -v $(pwd):/build ceiling_ui_builder bash -c "cp /app/release.tar /build/release.tar"
```

## Run a release
```shell
tar -xf release.tar
./bin/ceiling_ui start
```
