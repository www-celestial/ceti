# Basics

The simplest things first, one at a time: open a page, click, type, read a text, wait for something, take a
screenshot, and the same steps in a test. Each example is a part of one program, `basics.ce`: put the blocks one after
the other in that file, and run it.

```bash
cesia run --allow exec=firefox,net=127.0.0.1,read=work,write=work basics.ce
```

What follows each block is what it printed, with Firefox 160. `exec=firefox` lets the program start Firefox, `net=`
lets it serve its page and talk to Firefox, `read=work` and `write=work` give Firefox its profile in `work/firefox`.

## A page to drive

Ceti drives any page, on your app or on the web. So that these examples need nothing else, the program serves its own
page: a title, a button that counts, a field, a button that greets half a second after a click, and a list.

```cesia norun
use deps/www-celestial/ceti/src/browser
use std/fiber
use std/http
use std/io
use std/net
use std/sys

page = "<title>Shop</title>
<h1>Shop</h1>
<button onclick=\"n.textContent = +n.textContent + 1\">Add one</button> <span id=n>0</span>
<p><label>Name <input id=who></label></p>
<button onclick=\"setTimeout(() => out.textContent = 'Hello, ' + who.value + '!', 500)\">Greet</button>
<p id=out></p>
<ul><li>Coffee</li><li>Tea</li></ul>"
l = net.Listen(0)!
fiber.Spawn(() -> http.Serve(http.App() then http.Get("/", r -> http.Html(page)), listener = l))
site = "http://127.0.0.1:$(net.Port(l))/"
```

## Open a page

`browser.Firefox` starts Firefox, gives it to a function, and closes it when the function ends, whatever happened.
`browser.NewPage` opens a tab, `browser.Go` loads an address in it and waits until the page has loaded:

```cesia norun
defn open(b)
  p = browser.NewPage(b)?
  browser.Go(site, p)?
  browser.Eval("document.title", p)
end
io.Print(browser.Firefox(open, "work/firefox"))
```

```text
Ok("Shop")
```

Each step gives an `Ok` or an `Err`, and `?` stops the function at the first `Err`, which `Firefox` then gives back.

## Click

`browser.Click` clicks an element, as a person would, with the mouse. `browser.ByRole` finds it the way a person does:
a button named Add one.

```cesia norun
defn clickTwice(b)
  p = browser.NewPage(b)?
  browser.Go(site, p)?
  browser.Click(browser.ByRole("button", name = "Add one"), p)?
  browser.Click(browser.ByRole("button", name = "Add one"), p)?
  browser.Text("#n", p)
end
io.Print(browser.Firefox(clickTwice, "work/firefox"))
```

```text
Ok("2")
```

A selector is a locator, as `browser.ByRole`, `browser.ByLabel` or `browser.ByText`, or a CSS text, as `"#n"`, the
element whose id is `n`.

## Type

`browser.Type` types a text in a field, key by key. `browser.ByLabel` finds the field by its label, and
`browser.Value` reads what it holds:

```cesia norun
defn typeName(b)
  p = browser.NewPage(b)?
  browser.Go(site, p)?
  browser.Type(browser.ByLabel("Name"), "Ana", p)?
  browser.Value(browser.ByLabel("Name"), p)
end
io.Print(browser.Firefox(typeName, "work/firefox"))
```

```text
Ok("Ana")
```

## Read a text

`browser.Text` gives the text of an element, as the page shows it; `browser.Texts` the texts of every element that
matches:

```cesia norun
defn read(b)
  p = browser.NewPage(b)?
  browser.Go(site, p)?
  io.Print(browser.Text("h1", p)?)
  browser.Texts("li", p)
end
io.Print(browser.Firefox(read, "work/firefox"))
```

```text
Shop
Ok(["Coffee", "Tea"])
```

## Wait for something

Every step waits by itself for its element to be there and visible, 5 seconds at most. The greeting comes half a
second after the click; `browser.Text` waits for it, with no sleep in the program:

```cesia norun
defn greet(b)
  p = browser.NewPage(b)?
  browser.Go(site, p)?
  browser.Type(browser.ByLabel("Name"), "Ana", p)?
  browser.Click(browser.ByRole("button", name = "Greet"), p)?
  browser.Text("#out", p)
end
io.Print(browser.Firefox(greet, "work/firefox"))
```

```text
Ok("Hello, Ana!")
```

`browser.WaitFor` waits for an element and reads nothing; `timeout` gives another time, in seconds. A wait that runs
out is an `Err` that says what it saw:

```cesia norun
defn total(b)
  p = browser.NewPage(b)?
  browser.Go(site, p)?
  browser.WaitFor("#total", p, timeout = 1)
end
io.Print(browser.Firefox(total, "work/firefox"))
```

```text
Err({Kind: "timeout", Message: "#total: no element matches after 1 s"})
```

## Take a screenshot

`browser.Screenshot` gives the bytes of a PNG image of what Firefox shows, which `sys.Write` saves:

```cesia norun
defn shot(b)
  p = browser.NewPage(b)?
  browser.Go(site, p)?
  browser.Type(browser.ByLabel("Name"), "Ana", p)?
  browser.Click(browser.ByRole("button", name = "Greet"), p)?
  browser.WaitFor("#out", p)?
  sys.Write("work/page.png", browser.Screenshot(p, of = "body")?)
end
io.Print(browser.Firefox(shot, "work/firefox"))
```

```text
Ok(missing)
```

`work/page.png`:

![The page Shop as Firefox drew it: the title Shop, the button Add one and its count 0, the field Name holding Ana, the button Greet, the line Hello, Ana! under it, and the list Coffee, Tea.](images/basics-page.png)

## In a test

A test is a function whose name starts with `is`, in a file whose name ends with `.test.ce`, and gives `true` when all
is well. It serves its page on a free port and starts Firefox in `.cesia/firefox`, which `cesia test` keeps from one run
to the next. `tests/greet.test.ce`:

```cesia norun
use deps/www-celestial/ceti/src/browser
use std/fiber
use std/http
use std/net

page = "<p><label>Name <input id=who></label></p>
<button onclick=\"out.textContent = 'Hello, ' + who.value + '!'\">Greet</button>
<p id=out></p>"

defn isGreetsByName()
  l = net.Listen(0)!
  fiber.Spawn(() -> http.Serve(http.App() then http.Get("/", r -> http.Html(page)), listener = l))
  browser.Firefox(defn (b)
    p = browser.NewPage(b)?
    browser.Go("http://127.0.0.1:$(net.Port(l))/", p)?
    browser.Type(browser.ByLabel("Name"), "Ana", p)?
    browser.Click(browser.ByRole("button", name = "Greet"), p)?
    browser.Text("#out", p)? == "Hello, Ana!"
  end, ".cesia/firefox")
end
```

The test's permissions go in `cesia.toml`:

```toml
[test]
allow = ["exec=firefox", "net=127.0.0.1", "write=.cesia/firefox"]
timeout = "30"
```

```bash
cesia test tests
```

```text
1 passed, 0 failed
```

[Driving Firefox](guide.md) says the rest: other ways to find an element, forms, the mouse, frames and tabs, dialogs,
the console and the network, errors, several pages at once.
