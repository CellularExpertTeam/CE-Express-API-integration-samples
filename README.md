# CE Express API samples

Web samples for the ArcGIS Maps SDK for JavaScript that call the Cellular Expert (CE) Express API and show the results on a map.

Each sample is one HTML file with no build step, configuration file or helper library, in the same style as the Esri samples. It uses map components, Calcite and plain JavaScript.

| Sample | Description |
| --- | --- |
| [Quick RF prediction](quick-rf-prediction/) | Click on the map to place a transmitter and show its field strength coverage. |
| [EMF calculation (2D)](emf-2d/) | Calculate the EMF exposure of all cells in a workspace and show the result raster on a 2D scene. |
| EMF calculation (3D) | Coming soon: EMF exposure on building facades in a 3D scene. |

Live samples: https://cellularexpertteam.github.io/CE-Express-API-integration-samples/

## Requirements

- Access to a CE Express server and its API ([contact us](https://www.cellular-expert.com/#Contacts))
- An account on the ArcGIS Portal that the CE Express server uses for sign-in
- A workspace with cell templates. The EMF samples also need cells and the EMF module.
- A current browser with access to `js.arcgis.com`, where the ArcGIS Maps SDK for JavaScript 5.1 is loaded from

No ArcGIS API key is needed, as the samples use the `gray-vector` basemap.

## Connecting to the API

The samples do not contain a server address. A sample takes the CE Express API URL from the first of these that is set:

1. `CE_API_URL` at the top of the script
2. the `api` parameter in the page address, e.g. `?api=https://your-server/express/api`
3. the URL last used in this browser

If none is set, enter the URL in the panel and click Connect. The browser keeps the URL for all samples on the same site. To use another server, enter its URL and click Connect again.

Workspaces and cell templates are listed from the API. The last selection is kept as well.

## Running locally

The live samples are served over HTTPS, so they cannot call an API that only runs on plain HTTP. In that case, or to modify the samples, run them on your own computer.

The pages have to be served by a web server. Opening `index.html` directly from disk does not work, because browsers block modules and the Portal sign-in for local files.

On Windows, double-click `CLICK_ME_TO_START.bat`. It starts a small web server using the built-in PowerShell and opens http://localhost:8080. Close the window to stop it. Use `CLICK_ME_TO_START.bat -Port 8090` to run on another port.

On other systems, use any static web server in the repository folder:

```bash
python -m http.server 8080
# or
npx serve -l 8080
```

Then open http://localhost:8080/quick-rf-prediction/ or http://localhost:8080/emf-2d/.

## Settings

The settings are at the top of each sample's script:

```js
const CE_API_URL = ""; // e.g. "https://your-server/express/api"; empty = enter it on the page
const ESRI_APP_ID = ""; // optional OAuth app ID for the Portal sign-in
const DEFAULT_CELL_SIZE = 100;
const FIELD_STRENGTH_BANDS = [{ min: -110, color: "#2b83ba" }, ...];
```

| Setting | Description |
| --- | --- |
| `CE_API_URL` | Base URL of the CE Express API. When set, the URL field is hidden and the sample connects on load. |
| `ESRI_APP_ID` | OAuth app ID for the Portal sign-in. Can also be passed as `?appId=`. If empty, the app ID of the CE Express server is used (see [Sign-in](#sign-in)). |
| `DEFAULT_CELL_SIZE` | Initial raster resolution in metres. It can be changed in the panel. |
| `..._BANDS` | Raster colours. A band covers values from its `min` up to the `min` of the next band. The last band has no upper limit, and values below the first band are not drawn. |

Page parameters can be combined, e.g. `emf-2d/?api=https://your-server/express/api&appId=abc123`.

## Sign-in

The samples use the same sign-in as CE Express:

1. `GET /appInfo` returns the Portal URL (`portalUrl`) and OAuth app ID (`esriAppId`) of the server.
2. The ArcGIS Maps SDK opens the Portal sign-in. With an OAuth app ID this is the Portal login page, otherwise a user name and password dialog.
3. `POST /users/login` with `type: "esri"`, the Portal user name and the Portal token returns a CE Express API token. It is sent as the `token` parameter with all other requests.

If an OAuth app ID is used, every sample address has to be registered as a redirect URI of the app in the Portal, e.g. `https://cellularexpertteam.github.io/ce-express-api-samples/quick-rf-prediction/` or `http://localhost:8080/quick-rf-prediction/`. Otherwise the Portal returns `Invalid redirect_uri`. You can also register your own app in the Portal (Content > New item > Application > Settings > Register) and pass its ID with `?appId=`.

For testing, an existing CE Express API token can be passed with `?token=`, which skips the sign-in. Do not share links that contain a token.

## Structure

All samples use the same script layout, so a new sample can be started from a copy of an existing one.

| Part | Purpose |
| --- | --- |
| Settings | API URL, defaults and colours |
| `recall(key)`, `remember(key, value)` | Read and store values in `localStorage` (API URL, workspace, cell template) |
| `callCeApi(path, body)` | Call the CE Express API (POST if a body is given) and return the `data` part of the response |
| `signIn()` | Portal sign-in and CE Express login |
| `getWorkspace(id)`, `workspaceSpatialReference(workspace)` | Workspace details and coordinate system. The API uses the workspace coordinate system, so map points are converted with `projectOperator`. |
| `loadWorkspaces()`, `loadCellTemplates()` | Fill the workspace list (`GET /workspaces`) and cell template list (`GET /featureTemplates`) |
| Calculation | API calls of the sample. Result rasters are added as an `ImageryTileLayer` that reads the GeoTIFF directly from `.../calculations/tasks/{taskId}/results/files/{fileName}`. |
| Layer list | `arcgis-layer-list` with a legend and actions for the result rasters |

Some IDs and numbers are returned as text (e.g. `object_id: "1001"`, `epsg: "3346"`). The samples convert them with `Number()` or compare them with `String()`.

## Troubleshooting

| Message | Cause |
| --- | --- |
| `Cannot reach the CE Express API at ...` | Wrong API URL, the server is not reachable from the browser, or the live (HTTPS) samples are used with an HTTP API. In the last case, run the samples locally. |
| `Invalid redirect_uri` on the Portal page | The sample address is not registered as a redirect URI of the OAuth app (see [Sign-in](#sign-in)). |
| `invalid token` | The token in the address has expired or belongs to another server. Remove `?token=` and sign in again. |
| `No workspaces available` | The user has no CE Express workspaces. |
| `Could not start on port 8080` | The port is in use. Run `CLICK_ME_TO_START.bat -Port 8090`. |
| Blank page or cross-origin error | The page was opened from disk. Use `CLICK_ME_TO_START.bat` or another web server. |

## License

[MIT](LICENSE)
