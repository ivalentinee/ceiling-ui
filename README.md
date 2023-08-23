# Ceiling UI

- [Exploitation docs](/exploitation/EXPLOITATION.md)

Move along, nothing to see here.

## HTTP API
- [`GET /api/scenes`](http://localhost:4000/api/scenes) returns a [JSON](https://www.json.org/) with a list of available scenes
  ```json
  [
    { "name": "basic scene", "frame_count": 2 }
  ]
  ```

- `POST /api/scenes/run` with a payload of
  ```json
  { "name": "basic scene" }
  ```
  runs a scene called `basic scene`, like this:
  ```shell
  curl -H "Content-Type: application/json" http://localhost:4000/api/scenes/run -d '{"name": "basic scene"}'
  ```

- `POST /api/scenes/stop` stops scene execution

- `POST /api/scenes/reload` reloads all scenes from filesystem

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
