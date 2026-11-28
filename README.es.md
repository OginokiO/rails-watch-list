## Antecedentes y objetivos

¡Ahora es el momento de hacer una app con 3 modelos! Y lo adivinaste: vamos a introducir una relación muchos a muchos (`N:N`). Entonces, ¿de qué se trata? Bueno, es hora de que te construyas tu propia Watch List (lista de películas). Podrás crear listas en las que guardarás tus películas favoritas.

Estas son las **acciones de usuario** que queremos implementar en nuestra app:

- Como usuario, puedo ver todas mis listas de películas
- Como usuario, puedo crear una lista de películas
- Como usuario, puedo ver los detalles de una lista de películas
- Como usuario, puedo marcar una película (bookmark) dentro de una lista de películas
- Como usuario, puedo eliminar un bookmark

**Advertencia**: las películas ya van a venir sembradas (seed) en la base de datos, así que no hace falta implementar ninguna acción de usuario alrededor del modelo `movie`.

## Generación de la app Rails

**Nota**: en este punto ya deberías poder ejecutar estos pasos sin esta hoja de referencia (cheat sheet). No se te olvide el `--d postgresql` (lo vamos a hablar en la próxima sesión). 😉

```bash
rails new rails-watch-list -d postgresql --skip-action-mailbox --skip-ci -T
cd rails-watch-list
```

Ahora necesitamos crear la base de datos postgresql para esta nueva app de Rails.

```bash
rails db:create
```

Vamos a importar las specs del docente para poder `rake`ar nuestro progreso.

```bash
echo "gem 'rspec-rails', group: [ :test ]" >> Gemfile
echo "gem 'rails-controller-testing', group: [ :test ]" >> Gemfile
bundle install
rails db:migrate
rails db:test:prepare
git submodule add https://github.com/lewagon/fullstack-challenges-04-Rails-watch-list-specs.git spec
```

Podrás probar tu código con:

```bash
rails db:migrate RAILS_ENV=test  # Si agregaste una migración
rspec spec/models                # Lanzar las pruebas
```

Antes de empezar a programar, no te olvides de configurar tu app de Rails para Front-end, igual que en la clase de esta mañana: vamos a quitar Stimulus y a agregar Vue, Bootstrap y sus dependencias de JavaScript:

Primero vamos a quitar los códigos relacionados con Stimulus e instalar Vue.

Elimina los códigos de abajo en tu repositorio:

```rb
# config/importmap.rb
pin "@hotwired/stimulus", to: "stimulus.min.js", preload: true
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js", preload: true
pin_all_from "app/javascript/controllers", under: "controllers"
```

```js
// app/javascript/application.js
import "controllers";
```

Y las carpetas de abajo:

<pre class="bash hljs">
.
└── <strong style="color: #117B8D">app</strong>
    └── <strong style="color: #117B8D">javascript</strong>
        └── <strong style="color: #117B8D">controllers</strong>
</pre>

Agregando las gemas (gems) necesarias para este reto:

```ruby
# Gemfile
gem "autoprefixer-rails"
gem "bootstrap"
gem "font-awesome-sass", "~> 6.1"
gem "simple_form"
gem "sassc-rails" # Descomenta esta línea
```

Instalando Bootstrap y Vue usando importmap:

```bash
importmap pin bootstrap
```

```rb
# config/importmap.rb

# agrega estas dos líneas
pin "vue", to: 'https://cdn.jsdelivr.net/npm/vue@2.6.14/dist/vue.esm.browser.min.js'
pin_all_from "app/javascript/components", under: "components"
```

```bash
mkdir app/javascript/components
bundle install
rails generate simple_form:install --bootstrap
```

Ahora vamos a descargar las hojas de estilo (stylesheets) de Le Wagon:

```bash
rm -rf app/assets/stylesheets
curl -L https://github.com/lewagon/stylesheets/archive/vue.zip > stylesheets.zip
unzip stylesheets.zip -d app/assets && rm stylesheets.zip && mv app/assets/rails-stylesheets-vue app/assets/stylesheets
```

Finalmente, vamos a importar la biblioteca de JS de Bootstrap usando Webpack:

```js
// app/javascript/application.js
import "bootstrap";
```

No te olvides de hacer `commit` y `push` de tu trabajo con frecuencia.

## Specs

### 1 - Modelos

Dibuja el esquema con de tu db. Las tablas que necesitamos son `movies`, `lists` y `bookmarks`. Piensa en las relaciones entre las tablas y quién es el que guarda las _referencias_. 😉

![](https://raw.githubusercontent.com/lewagon/fullstack-images/master/rails/watch-list/db.png)

Una vez que termines de diseñar el esquema, es hora de implementar los modelos dentro de tu app. Asegúrate de configurarlos con los atributos, validaciones y asociaciones correctos, usando las pruebas como guía junto con las especificaciones que se encuentran abajo.

**Importante**

Para probar tu código, no uses `rake`, sino:

```bash
rspec spec/models
```

para solo ejecutar las pruebas específicas de modelos que se encuentran en la carpeta `spec/models`.

Asegúrate de que todas las pruebas pasen correctamente antes de pasar a las partes 2 y 3 de este reto.

#### Atributos

- Una **movie** (película) tiene un **title** (título) (por ejemplo, `"Wonder Woman 1984"`), un **overview** (sinopsis) (`"Wonder Woman comes into conflict with the Soviet Union during the Cold War in the 1980s!"`), un **poster url** (URL del póster) y un **rating** (calificación) (6.9).
- Una **list** (lista) tiene un **name** (nombre) (por ejemplo, `"Drama"`, `"Comedy"`, `"Classic"`, `"To rewatch"`, ... )
- Un **bookmark** agrega una película a una lista (por ejemplo, Wonder Woman se agregó a la watch list de "Girl Power"). Así que cada **bookmark** hace referencia a una película y a una lista, con un **comment** (comentario). El campo **comment** es para que el usuario agregue una pequeña nota al bookmark (por ejemplo, Alan Turing recomendó esta película).

#### Validación

- Una película debe tener un título único y un overview (sinopsis).
- Una lista debe tener un nombre único.
- Un bookmark debe estar ligado a una película y a una lista, y el par [movie, list] debe ser único.
- El comment (comentario) de un bookmark no puede ser menor a 6 caracteres.

#### Asociaciones

- Una lista tiene muchos bookmarks
- Una lista tiene muchas películas a través de bookmarks
- Una película tiene muchos bookmarks
- Un bookmark pertenece a una película
- Un bookmark pertenece a una lista
- No puedes eliminar una película si está referenciada en al menos un bookmark.
- Cuando eliminas una lista, debes eliminar todos los bookmarks asociados (pero no las películas, ya que pueden estar referenciadas en otras listas).

### 2 - Sembrar las películas (seed)

**Nuestra app no permitirá que los usuarios creen películas**.
En su lugar, generaremos un seed estático de películas para elegir.
Escribe este seed, por ejemplo:

```ruby
# db/seeds.rb
Movie.create(title: "Wonder Woman 1984", overview: "Wonder Woman comes into conflict with the Soviet Union during the Cold War in the 1980s", poster_url: "https://image.tmdb.org/t/p/original/8UlWHLMpgZm9bx6QYh0NFoq67TZ.jpg", rating: 6.9)
Movie.create(title: "The Shawshank Redemption", overview: "Framed in the 1940s for double murder, upstanding banker Andy Dufresne begins a new life at the Shawshank prison", poster_url: "https://image.tmdb.org/t/p/original/q6y0Go1tsGEsmtFryDOJo3dEmqu.jpg", rating: 8.7)
Movie.create(title: "Titanic", overview: "101-year-old Rose DeWitt Bukater tells the story of her life aboard the Titanic.", poster_url: "https://image.tmdb.org/t/p/original/9xjZS2rlVxm8SFx8kPC3aIGCOYQ.jpg", rating: 7.9)
Movie.create(title: "Ocean's Eight", overview: "Debbie Ocean, a criminal mastermind, gathers a crew of female thieves to pull off the heist of the century.", poster_url: "https://image.tmdb.org/t/p/original/MvYpKlpFukTivnlBhizGbkAe3v.jpg", rating: 7.0)
```

### Opcional:

Diviértete y siembra (seed) películas falsas usando la [gema faker](https://github.com/faker-ruby/faker).

Aún mejor, siembra películas reales usando [esta API](https://developers.themoviedb.org/3/movies/get-top-rated-movies) (con las librerías `open-uri` y `json` de ruby).

**Configuración de la API**

Los endpoints de la API requieren que te registres y generes una API key. Ya que el proceso para hacerlo es bastante largo, en Le Wagon te proporcionamos amablemente un **proxy** hacia esa API. Gracias a este proxy, podrás usar esa API sin generar una API key por tu cuenta. ¡Debes usar esta herramienta solo para este reto! ¡Confiamos en ti!

Así funciona:

1. la API te diría: usa `https://api.themoviedb.org/3/movie/top_rated?api_key=<your_api_key>`
2. Lo que debes hacer es reemplazar esta parte de la URL `https://api.themoviedb.org/3` por `http://tmkitt.lewagon.com/db`
3. Puedes [probarlo aquí](http://tmkitt.lewagon.com/db/movie/top_rated)

**Imágenes de las películas**

Para entender cómo obtener las imágenes de las películas desde la API, asegúrate de leer con atención [esta página](https://developers.themoviedb.org/3/getting-started/images) en la documentación.

### 3 - Rutas, controlador, vistas para listas

**Importante**

No uses `rake` para programar la parte aplicativa. Es hora de lanzar un `rails s` en tu terminal y abrir un navegador en [http://localhost:3000/](http://localhost:3000/). Programa siempre en silos:

- empieza con la **ruta** (route),
- luego empieza a programar el **controlador**,
- finalmente empieza a programar la **vista** y refresca tu navegador.

Cuando tu feature esté terminado (y se vea bien), pasa a la siguiente y ¡repite el proceso!

Cuando creas que terminaste el **reto completo**, usa `rake` para asegurarte de que cumple con las specs.

**Funcionalidades (Features)**
Una vez más, debes tener una idea precisa de las funcionalidades de tu app para poder construir tus rutas. Aquí está la lista de funcionalidades:

- Un usuario puede ver todas las listas

```
GET "lists"
```

- Un usuario puede ver los detalles de una lista dada y su nombre

```
GET "lists/42"
```

- Un usuario puede crear una nueva lista

```
GET "lists/new"
POST "lists"
```

### 4 - Rutas, controlador, vistas para bookmarks

- Un usuario puede agregar un nuevo bookmark (par película/lista) a una lista existente
- Revisa la [documentación](https://github.com/heartcombo/simple_form#associations) de `simple_form` sobre `f.association` para crear fácilmente un desplegable (dropdown) de selección para nuestra lista de películas.

```
GET "lists/42/bookmarks/new"
POST "lists/42/bookmarks"
```

- Un usuario puede eliminar un bookmark de una lista. ¿Cómo podemos hacer de nuevo un enlace (link) de eliminación?

```
DELETE "bookmarks/25"
```

¿Necesitamos un `MoviesController`?

### 5 - Diseñar a medida que vamos

Ahora es hora de hacer un bonito front-end. ¡Hora de jugar con CSS! 😊 Ve a checar [dribbble](https://dribbble.com/) o [onepagelove](https://onepagelove.com/) para encontrar inspiración.

No te olvides de que puedes tener imágenes locales en la carpeta `app/assets/images`. O aún mejor, puedes pedirle al usuario una `image_url` cuando el usuario agrega una lista nueva.

![](https://raw.githubusercontent.com/lewagon/fullstack-images/master/rails/watch-list/homepage.png)

![](https://raw.githubusercontent.com/lewagon/fullstack-images/master/rails/watch-list/showpage.png)

### 6 - Formulario de nuevo bookmark en la página de detalle de la lista (Opcional)

Intenta poner el "formulario de nuevo bookmark" en la página de la lista misma, no en una página aparte, para que no tengas que salir de la página de la lista para agregar una película nueva. ¿Qué cambia en las rutas? Y en los controladores?

### 7 - Tom Select en el desplegable de películas (Opcional)

¡Vamos a agregar un paquete de JavaScript a nuestra app de Rails! Puedes ver la clase e intentar aplicar `tom-select` a tu desplegable de películas.

Usando importmap para instalar `tom-select`:

```bash
importmap pin tom-select
```

Para hacerlo:

- Configurando Vue, crea una instancia de Vue y selecciona la página en la propiedad `el`.
- Usando la etiqueta `select` del desplegable de películas
- Adapta uno de los fragmentos de código de los [ejemplos básicos](https://tom-select.js.org/examples/) para instanciar un Tom Select en la instancia de Vue.

### 8 - Reseñas de la lista (Opcional)

Todos deberían poder comentar y contarnos qué pensaron de nuestra colección de películas. ¡Vamos a agregar algunas reseñas a nuestras listas!

![](https://raw.githubusercontent.com/lewagon/fullstack-images/master/rails/watch-list/reviews.png)

### 9 - Ir más allá

- Agregar la posibilidad de buscar películas.
- Agregar [typed.js](http://www.mattboldt.com/demos/typed-js/) para tener un título divertido (funky) en nuestra página de inicio.
- Algunas animaciones bonitas de [animate on scroll](https://michalsnik.github.io/aos/) para nuestros bookmarks mientras hacemos scroll hacia abajo en la página de detalle de una lista.
- Usar [`star-rating.js`](https://github.com/pryley/star-rating.js/blob/master/README.md) para mostrar estrellas en lugar de un input normal en el formulario de reseñas.

Una vez más, usa Vue al implementar el comportamiento de JavaScript en tu app ⚠️
