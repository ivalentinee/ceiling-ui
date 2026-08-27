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

## Build a release (linux/arm64)
```shell
docker build -t ceiling_ui --target=dev .
docker run --rm -v $(pwd):/app ceiling_ui bash -c "MIX_ENV=prod mix do assets.deploy, mix phx.digest"
docker build -t ceiling_ui_arm64 . -f Dockerfile.arm64
docker run --rm -v $(pwd):/build --platform=linux/arm64 ceiling_ui_arm64 bash -c "cp /app/release.tar /build/release.tar"
```

## Run a release
```shell
tar -xf release.tar
./bin/ceiling_ui start
```
