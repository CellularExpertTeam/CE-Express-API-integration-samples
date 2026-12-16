# EMF calculation (2D)

Calculates the EMF (electromagnetic field) exposure of all cells in a workspace and shows the result raster on the map. The calculation runs as a task on the CE Express server; the sample follows it until it is finished.

## How it works

1. **Workspaces, cell templates and cells.** `GET /workspaces` and `GET /featureTemplates` fill the workspace and cell template lists. `GET /{workspaceId}/features/cells` returns the cells of the selected workspace (reloaded when another workspace is selected); they are shown as wedges pointing along their azimuth (coordinates converted from the workspace coordinate system).
2. **EMF calculation task.**

   ```
   POST /{workspaceId}/calculations/emf?token=…
   { "calculationName": "EMF sample", "cellIds": [ … ], "cellTemplateId": 1001, "cellSize": 10 }
   ```

   returns the task ID. The cell template provides values the cells do not define. Requires the EMF module.
3. **Task status.** `GET /{workspaceId}/calculations/tasks/{taskId}?getFullData=false` is polled every 2 seconds until `calculation_status_id` is `2` (done); `0` is queued, `1` running, higher values mean the task failed. The latest `task_log` entry is shown as progress.
4. **Result raster.** `emf.tif` (exposure in mW/m²) is streamed from
   `GET /{workspaceId}/calculations/tasks/{taskId}/results/files/emf.tif?volatile=false` into an `ImageryTileLayer`. The same task also produces `emfMvm.tif` (field strength in mV/m).

Use the layer list to show or hide layers, and the **…** menu of a result to **Zoom to** it or **Remove** it.

## Settings

At the top of the script: `CE_API_URL`, `ESRI_APP_ID`, `DEFAULT_CELL_SIZE` and the colours of the raster in mW/m² (`EMF_BANDS`). See [Connecting to the API](../README.md#connecting-to-the-api) for how the API URL is set.
