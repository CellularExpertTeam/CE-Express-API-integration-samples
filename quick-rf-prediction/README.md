# Quick RF prediction

Click on the map to place a transmitter. The CE Express API calculates its field strength coverage straight away and the result raster is shown on the map. The prediction is recalculated whenever you click somewhere else or change any value in the panel.

## How it works

1. **Workspaces and cell templates.** `GET /workspaces` lists the workspaces of the signed-in user. `GET /featureTemplates` returns the cell templates of the server; they are listed by name. Selecting a template fills the cell parameter inputs with its values (antenna, frequency, power, prediction model, …), so the request starts from values that exist on the server. Every value can then be changed in the panel.
2. **Transmitter position in workspace coordinates.** The clicked map point is converted to the workspace coordinate system (`GET /workspaces/{workspaceId}` → `epsg`).
3. **Quick RF prediction.** One request runs the calculation and returns the finished task:

   ```
   POST /{workspaceId}/calculations/quickRf?token=…
   {
     "calculationName": "Quick RF prediction sample",
     "cellSize": 100,
     "cell": {
       "x": …, "y": …, "cell_name": "Quick RF prediction sample",
       "height": 30, "azimuth": 0, "tilt": 0, "electrical_tilt": 0,
       "frequency": 900, "bandwidth": 0.015, "power": 43, "misc_loss": 0,
       "tx_mimo": 1, "subcarrier_spacing": 15, "antenna_id": 55,
       "prediction_model_id": 3, "prediction_model_configuration_id": 2
     }
   }
   ```

   The response contains the task ID (`object_id`) and the result files (`result_list`), for example `cell_0_fs1.tif`.
4. **Result raster.** The field strength raster (dBm) is streamed from
   `GET /{workspaceId}/calculations/tasks/{taskId}/results/files/{fileName}?volatile=true` into an `ImageryTileLayer`, replacing the previous result. Quick prediction results are temporary (volatile), unlike calculations in the task history.

Changes made while a prediction is running are calculated straight after it.

## Cell parameters

| Input | API parameter | Unit |
| --- | --- | --- |
| Height | `height` | m above ground |
| Azimuth | `azimuth` | degrees from north |
| Mech. tilt / Elec. tilt | `tilt` / `electrical_tilt` | degrees |
| Frequency | `frequency` | MHz |
| Bandwidth | `bandwidth` | MHz (0.015 for technologies other than 4G/5G) |
| Power | `power` | dBm |
| Misc. loss | `misc_loss` | dB |
| TX MIMO | `tx_mimo` | 1, 2, 4, 8, 16, 32 or 64 |
| Subcarrier sp. | `subcarrier_spacing` | kHz (15 for technologies other than 4G/5G) |
| Antenna ID | `antenna_id` | antenna in the server's antenna database |
| Prediction model ID / Model config. ID | `prediction_model_id` / `prediction_model_configuration_id` | as defined on the server |

The list of parameters is the `CELL_PARAMETERS` array in the script: add an entry there to show and send another parameter.

## Settings

At the top of the script: `CE_API_URL`, `ESRI_APP_ID`, `DEFAULT_CELL_SIZE` and the colours of the raster in dBm (`FIELD_STRENGTH_BANDS`). See [Connecting to the API](../README.md#connecting-to-the-api) for how the API URL is set.
