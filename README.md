# Ceti

Ceti drives Firefox from [Cesia](https://github.com/www-celestial/cesia-lang): it opens a page, finds an element the
way a person would, by its role, its label or its text, clicks, types, reads what the page says and takes screenshots.
Use it to test your web apps, or to automate pages. It speaks WebDriver BiDi, which Firefox serves itself, so all you
need is Firefox and Cesia: no Node, no driver to download.

**Documentation: https://www-celestial.github.io/ceti/** (in French: https://www-celestial.github.io/ceti/fr/)

## Install

In a project made with `cesia new`:

```bash
cesia pkg add github.com/www-celestial/ceti@v0.1.0 src/browser
```

Firefox must be installed, as the command `firefox`. Ceti needs Cesia 1.3 or later.

## A first run

This program serves a tiny page and has Firefox fill it in. Save it as `visit.ce`:

```cesia
use deps/www-celestial/ceti/src/browser
use std/fiber
use std/http
use std/io
use std/net
use std/sys

page = "<label>Name <input id=who></label> <button onclick=\"out.textContent = 'Hello, ' + who.value\">Go</button> <p id=out></p>"
app = http.App() then http.Get("/", r -> http.Html(page))
l = net.Listen(0)!
fiber.Spawn(() -> http.Serve(app, listener = l))

defn visit(b)
  p = browser.NewPage(b)?
  browser.Go("http://127.0.0.1:$(net.Port(l))/", p)?
  browser.Type(browser.ByLabel("Name"), "Ana", p)?
  browser.Click(browser.ByRole("button", name = "Go"), p)?
  io.Print(browser.Text("#out", p)?)
  sys.Write("page.png", browser.Screenshot(p)?)
end

browser.Firefox(visit, "work/firefox")
```

```bash
cesia run --allow exec=firefox,net=127.0.0.1,read=work,write=work,write=page.png visit.ce
```

It prints `Hello, Ana` and saves what Firefox saw in `page.png`. Firefox runs headless, on a fresh profile in
`work/firefox`, and is closed when `visit` ends, whether it succeeded, failed or panicked. Each step waits by itself
for its element to be there and visible.

`exec=firefox` is total trust: a program that may start Firefox could start it with any arguments. Give it only to
programs you trust.

## How it fits

Ceti is one piece of a small family that works together. [Cesia](https://www-celestial.github.io/cesia-lang/) is the
language; [Cepheus](https://www-celestial.github.io/cepheus/) is the database; [Centauri](https://www-celestial.github.io/centauri/)
is the web framework, and [Ceres](https://www-celestial.github.io/ceres/) draws its pages. Ceti opens those pages in
Firefox and checks them as a user would, from a `cesia test`. [Cemacs](https://www-celestial.github.io/cemacs/) is the
editor you can write all of it in.

## Learn more

[Basics](docs/book/basics.md) shows the simplest things one at a time: open a page, click, type, read a text, wait for
something, take a screenshot, and the same steps in a test.

[The guide](docs/book/guide.md) shows the rest, each with an example: pages, tabs, popups and frames, finding elements
and waiting, forms, the mouse, dialogs, the console and the network, downloads, screenshots and PDF, errors, and tests.

Ceti never hides that a program drives the browser: `navigator.webdriver` stays `true`, and there is no stealth mode.
Not yet there: Chrome and Edge, HTML drag and drop, touch screens, video. MIT licence.
