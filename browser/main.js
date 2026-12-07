import * as flowhawk from "@flowhawk/browser";

// A Web pages key is public by design: it can only send data and read the page's collection settings.
flowhawk.init({
  service: "shop-web",
  apiKey: import.meta.env.VITE_FLOWHAWK_BROWSER_KEY,
  endpoint: import.meta.env.VITE_FLOWHAWK_URL || "https://api.flowhawk.dev",
  environment: import.meta.env.VITE_FLOWHAWK_ENVIRONMENT || "production",
});

const out = document.querySelector("#out");
const show = async (res) => (out.textContent = `${res.status} ${await res.text()}`);

document.querySelector("#products").onclick = async () => {
  flowhawk.addAction("load products");
  show(await fetch("/products"));
};

document.querySelector("#checkout").onclick = async () => {
  flowhawk.addAction("check out");
  show(await fetch("/checkout", { method: "POST" }));
};

document.querySelector("#declined").onclick = async () => {
  flowhawk.addAction("check out", { card: "declined" });
  const res = await fetch("/checkout?card=declined", { method: "POST" });
  show(res);
  if (!res.ok) console.warn("checkout failed with", res.status);
};

document.querySelector("#crash").onclick = () => {
  // An uncaught error goes to Issues with the page, the browser and the session replay.
  throw new Error("cart total is not a number");
};
