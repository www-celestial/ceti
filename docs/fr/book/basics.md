# Les bases

Les choses les plus simples d'abord, une à une : ouvrir une page, cliquer, taper, lire un texte, attendre quelque chose,
faire une capture d'écran, et les mêmes étapes dans un test. Chaque exemple est une partie d'un seul programme,
`basics.ce` : mettez les blocs l'un après l'autre dans ce fichier, et lancez-le.

```bash
cesia run --allow exec=firefox,net=127.0.0.1,read=work,write=work basics.ce
```

Ce qui suit chaque bloc est ce qu'il a affiché, avec Firefox 160. `exec=firefox` permet au programme de lancer Firefox,
`net=` de servir sa page et de parler à Firefox, `read=work` et `write=work` donnent à Firefox son profil dans
`work/firefox`.

## Une page à piloter

Ceti pilote n'importe quelle page, celle de votre application ou une page du web. Pour que ces exemples n'aient besoin
de rien d'autre, le programme sert sa propre page : un titre, un bouton qui compte, un champ, un bouton qui salue une
demi-seconde après un clic, et une liste.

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

## Ouvrir une page

`browser.Firefox` lance Firefox, le donne à une fonction, et le ferme quand la fonction finit, quoi qu'il soit arrivé.
`browser.NewPage` ouvre un onglet, `browser.Go` y charge une adresse et attend que la page soit chargée :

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

Chaque étape donne un `Ok` ou un `Err`, et `?` arrête la fonction au premier `Err`, que `Firefox` rend alors.

## Cliquer

`browser.Click` clique sur un élément, comme le ferait une personne, avec la souris. `browser.ByRole` le trouve comme
une personne le trouve : un bouton nommé Add one.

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

Un sélecteur est un locator, comme `browser.ByRole`, `browser.ByLabel` ou `browser.ByText`, ou un texte CSS, comme
`"#n"`, l'élément dont l'id est `n`.

## Taper

`browser.Type` tape un texte dans un champ, touche par touche. `browser.ByLabel` trouve le champ par son libellé, et
`browser.Value` lit ce qu'il contient :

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

## Lire un texte

`browser.Text` donne le texte d'un élément, tel que la page le montre ; `browser.Texts` les textes de tous les éléments
qui correspondent :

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

## Attendre quelque chose

Chaque étape attend d'elle-même que son élément soit là et visible, 5 secondes au plus. Le message d'accueil arrive une
demi-seconde après le clic ; `browser.Text` l'attend, sans pause dans le programme :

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

`browser.WaitFor` attend un élément et ne lit rien ; `timeout` donne un autre délai, en secondes. Une attente qui
s'épuise est un `Err` qui dit ce qu'elle a vu :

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

## Faire une capture d'écran

`browser.Screenshot` donne les octets d'une image PNG de ce que montre Firefox, que `sys.Write` enregistre :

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

`work/page.png` :

![La page Shop telle que Firefox l'a dessinée : le titre Shop, le bouton Add one et son compte 0, le champ Name qui contient Ana, le bouton Greet, la ligne Hello, Ana! en dessous, et la liste Coffee, Tea.](../../book/images/basics-page.png)

## Dans un test

Un test est une fonction dont le nom commence par `is`, dans un fichier dont le nom finit par `.test.ce`, et qui donne
`true` quand tout va bien. Il sert sa page sur un port libre et lance Firefox dans `.cesia/firefox`, que `cesia test`
garde d'une exécution à l'autre. `tests/greet.test.ce` :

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

Les permissions du test vont dans `cesia.toml` :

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

[Piloter Firefox](guide.md) dit le reste : les autres façons de trouver un élément, les formulaires, la souris, les
frames et les onglets, les dialogues, la console et le réseau, les erreurs, plusieurs pages à la fois.
