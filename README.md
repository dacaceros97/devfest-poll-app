DevFest Poll App

Esta es la aplicación de demostración para la charla "De la Idea a la App en Minutos: Prototipado Rápido con Firebase y Flutter" presentada en el GDG DevFest.

Es una aplicación web de encuestas en tiempo real que permite a los asistentes votar por su tecnología favorita y al presentador (admin) ver los resultados en un dashboard en vivo.

Tecnologías Utilizadas

Flutter Web: Para construir una única aplicación que corre en el navegador.

Cloud Firestore: Como base de datos NoSQL en tiempo real para almacenar los votos y los alias.

Firebase Hosting: Para desplegar la aplicación web al mundo en segundos.

Configuración del Proyecto

Prerrequisitos

Tener Flutter instalado.

Tener Node.js instalado.

Instalar Firebase CLI:

npm install -g firebase-tools

Conectar tu proyecto local de Flutter a tu proyecto de Firebase (si aún no lo has hecho):

flutterfire configure

1. Configurar la Base de Datos (¡Importante!)

La aplicación espera que exista un documento en Firestore para funcionar. Ve a tu consola de Firebase -> Firestore Database y crea lo siguiente:

Colección: polls

ID del Documento: devfest_poll_1

Campos:

question_title (string) - Valor: ¿Cuál es tu backend favorito?

options (map) - Con los siguientes campos anidados:

java (number) - Valor: 0

node (number) - Valor: 0

python (number) - Valor: 0

other (number) - Valor: 0

La subcolección votes se creará automáticamente cuando alguien emita el primer voto.

2. Instalar Dependencias

flutter pub get

3. Ejecutar Localmente

Para correr la aplicación en tu navegador (modo debug):

flutter run -d chrome --web-port=8081

La vista de votante (invitado) estará en: http://localhost:8081/#/

La vista de admin (dashboard) estará en: http://localhost:8081/#/dashboard

Acceso de Administrador

Para acceder al dashboard, la aplicación no usa autenticación, sino una palabra clave secreta:

Abre la app (serás dirigido a /login).

En el campo de alias, escribe la palabra clave: tecnologiagoogle

Serás redirigido al /dashboard.

Cualquier otro alias te llevará a la pantalla de votación.

Comandos de Despliegue (Firebase Hosting)

Estos son los comandos que usamos para poner la app en producción.

1. Construir la App Web

Este comando compila tu código de Dart a HTML/JavaScript y lo coloca en la carpeta build/web.

flutter build web

2. Desplegar en Firebase

Este comando toma el contenido de build/web (configurado en firebase.json) y lo sube a Firebase Hosting, haciéndolo público.

firebase deploy

Comandos Adicionales de Hosting

Para "apagar" tu sitio temporalmente sin borrarlo:

firebase hosting:disable

Para volver a activarlo:

firebase hosting:enable
