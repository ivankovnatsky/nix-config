# mcp 1.x for open-webui only: open-webui 0.12.3 still calls
# mcp.client.streamable_http.streamablehttp_client(headers=, auth=,
# httpx_client_factory=), which mcp 2 replaced with streamable_http_client(
# http_client=httpx2.AsyncClient). Drop once open-webui supports mcp 2.
{
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  uv-dynamic-versioning,
  anyio,
  httpx,
  httpx-sse,
  jsonschema,
  pydantic,
  pydantic-settings,
  pyjwt,
  python-multipart,
  sse-starlette,
  starlette,
  uvicorn,
}:

buildPythonPackage (finalAttrs: {
  pname = "mcp";
  version = "1.27.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "modelcontextprotocol";
    repo = "python-sdk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qvbGyF0PVC626yCgUqOYmA1zOmvI3/bC7l7HhfOtKH8=";
  };

  build-system = [
    hatchling
    uv-dynamic-versioning
  ];

  pythonRelaxDeps = [ "pydantic-settings" ];

  dependencies = [
    anyio
    httpx
    httpx-sse
    jsonschema
    pydantic
    pydantic-settings
    pyjwt
    python-multipart
    sse-starlette
    starlette
    uvicorn
  ];

  # Upstream suite is flaky in the sandbox (see the nixpkgs mcp 1.x package).
  doCheck = false;

  pythonImportsCheck = [ "mcp" ];
})
