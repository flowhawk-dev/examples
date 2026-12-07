// The SDK starts first, before express is loaded, so it can instrument it.
const flowhawk = require("@flowhawk/sdk-node");
flowhawk.init({ service: "shop-node" });

const express = require("express");

const app = express();
const products = [
  { id: "p1", name: "Coffee beans", price: 14 },
  { id: "p2", name: "Grinder", price: 89 },
  { id: "p3", name: "Filter papers", price: 4 },
];

app.get("/products", (req, res) => {
  console.log(`listed ${products.length} products`);
  res.json(products);
});

app.post("/checkout", (req, res) => {
  console.log("checkout started");
  if (req.query.card === "declined") {
    console.warn("payment refused by the card issuer");
    throw new Error("card declined");
  }
  res.json({ order: `ord_${Date.now()}` });
});

app.get("/health", (req, res) => res.send("ok"));

// Answer errors with JSON. recordError keeps the error on the request, so it shows up in Issues.
app.use((err, req, res, next) => {
  flowhawk.recordError(err);
  res.status(500).json({ error: err.message });
});

const port = Number(process.env.PORT || 8080);
const server = app.listen(port, () => console.log(`shop-node listening on http://localhost:${port}`));

// Flush what is buffered before the process exits.
process.on("SIGTERM", stop);
process.on("SIGINT", stop);
async function stop() {
  server.close();
  await flowhawk.shutdown();
  process.exit(0);
}
