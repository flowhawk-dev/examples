# Browser example

A page with four buttons that sends page loads, clicks, browser errors and session replays to Flowhawk with [`@flowhawk/browser`](https://www.npmjs.com/package/@flowhawk/browser). Its requests go to one of the backend examples, so a click and the backend request it caused show as one trace.

## Run it

Create a **Web pages** key in Flowhawk under **Settings > API keys**. That key is meant to be public: it can send data and read the page's collection settings, nothing else.

Start any backend example on port 8080 first (for example `cd ../node && npm start`), then:

```sh
npm install
VITE_FLOWHAWK_BROWSER_KEY=<your Web pages key> npm run dev
```

Open http://localhost:5173 and click around. **Throw a browser error** sends an uncaught error to Issues, with the session replay next to it. The page shows up in Flowhawk as `shop-web`.

`VITE_FLOWHAWK_ENVIRONMENT` defaults to `production`. Set `BACKEND_URL` if your backend isn't on port 8080.

Guide: [Browser on flowhawk.dev](https://flowhawk.dev/docs/sending-data#browser), and [JavaScript error monitoring](https://flowhawk.dev/integrations/javascript-error-monitoring).
