# Ceti

Ceti pilote Firefox depuis [Cesia](https://github.com/www-celestial/cesia-lang) : il ouvre une page, trouve un élément
comme le ferait une personne, par son rôle, son label ou son texte, clique, tape, lit ce que dit la page et fait des
captures d'écran. Servez-vous-en pour tester vos apps web, ou pour automatiser des pages. Il parle WebDriver BiDi, le
protocole que Firefox sert lui-même : il ne faut que Firefox et Cesia, ni Node, ni driver à télécharger.

**Documentation : https://www-celestial.github.io/ceti/fr/** (en anglais : https://www-celestial.github.io/ceti/)

## Installation

Dans un projet créé par `cesia new` :

```bash
cesia pkg add github.com/www-celestial/ceti@v0.1.0 src/browser
```

Firefox doit être installé, avec la commande `firefox`. Ceti demande Cesia 1.3 ou plus récent.

## Un premier essai

Ce programme sert une toute petite page et la fait remplir par Firefox. Enregistrez-le sous `visit.ce` :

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

Il affiche `Hello, Ana` et garde ce qu'a vu Firefox dans `page.png`. Firefox tourne en headless (sans fenêtre), sur un
profil neuf dans `work/firefox`, et il est fermé quand `visit` se termine, qu'elle ait réussi, échoué ou paniqué.
Chaque étape attend d'elle-même que son élément soit là et visible.

`exec=firefox`, c'est une confiance totale : un programme qui peut lancer Firefox pourrait le lancer avec n'importe
quels arguments. Ne la donnez qu'aux programmes auxquels vous faites confiance.

## Comment il s'insère

Ceti est une pièce d'une petite famille qui marche ensemble. [Cesia](https://www-celestial.github.io/cesia-lang/) est
le langage ; [Cepheus](https://www-celestial.github.io/cepheus/) la base de données ; [Centauri](https://www-celestial.github.io/centauri/)
le framework web, et [Ceres](https://www-celestial.github.io/ceres/) dessine ses pages. Ceti ouvre ces pages dans
Firefox et les vérifie comme le ferait un utilisateur, depuis un `cesia test`.
[Cemacs](https://www-celestial.github.io/cemacs/) est l'éditeur où écrire tout cela.

## Pour aller plus loin

[Les bases](docs/fr/book/basics.md) montrent les choses les plus simples une à une : ouvrir une page, cliquer, taper,
lire un texte, attendre quelque chose, faire une capture d'écran, et les mêmes étapes dans un test.

[Le guide](docs/fr/book/guide.md) montre le reste, chaque fois avec un exemple : les pages, les onglets, les popups et
les frames, trouver des éléments et attendre, les formulaires, la souris, les dialogues, la console et le réseau, les
téléchargements, les captures d'écran et le PDF, les erreurs, et les tests.

Ceti ne cache jamais qu'un programme pilote le navigateur : `navigator.webdriver` reste `true`, et il n'y a pas de mode
furtif. Pas encore là : Chrome et Edge, le glisser-déposer du HTML, les écrans tactiles, la vidéo. Licence MIT.
