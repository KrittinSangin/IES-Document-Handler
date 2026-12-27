import { createApp } from "./app.js";
import { checkDatabase } from "./database.js";

const port = Number(process.env.PORT ?? 3000);
createApp(checkDatabase).listen(port, () => {
  console.log("IES API listening on port", port);
});
