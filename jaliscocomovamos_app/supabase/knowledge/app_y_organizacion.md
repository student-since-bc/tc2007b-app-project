<!--
Base de conocimiento del chatbot (texto que el bot puede citar).
Formato: cada fragmento empieza con una línea  "## id | título | tipo"
  tipo = app | organizacion      (los datos de la encuesta se generan solos desde la base de datos)
Reglas para editar:
  - Un fragmento = una idea. Corto (40-120 palabras). Una respuesta por fragmento.
  - Escribe solo lo que la app REALMENTE hace. Si no estás seguro, no lo escribas.
  - Después de editar: node supabase/scripts/ingest_rag.mjs
-->

## org-quienes-somos | Qué es Jalisco Cómo Vamos | organizacion
Jalisco Cómo Vamos (JCV) es un observatorio ciudadano que monitorea indicadores de calidad de vida para formular mejores políticas públicas e impulsar iniciativas ciudadanas en el Área Metropolitana de Guadalajara (AMG) y Jalisco.

## org-mision | Misión y objetivo de Jalisco Cómo Vamos | organizacion
La misión de JCV es ser una organización innovadora y dinámica que involucra a ciudadanos, gobierno, medios y universidades para actuar corresponsablemente en la mejora del Área Metropolitana de Guadalajara y Jalisco. Su objetivo es mejorar las condiciones de vida de las personas mediante la generación y comunicación de información producto de sus investigaciones.

## org-principios | Principios de Jalisco Cómo Vamos | organizacion
Principios de JCV: (1) Carácter ciudadano: no participan quienes desempeñen cargos públicos o pertenezcan a partidos políticos. (2) Independencia financiera: no reciben fondos ni recursos de ningún orden de gobierno o partidos políticos; su trabajo depende de donativos de la ciudadanía.

## org-contacto | Contacto de Jalisco Cómo Vamos | organizacion
Sitio web: https://www.jaliscocomovamos.org. Correo de contacto: contacto@jaliscocomovamos.org. Ambos aparecen en la pestaña JCV de la app. Úsalos para dudas sobre la organización, para reportar errores de la app, para dar sugerencias de cambios o para contactar a las personas que administran la app.

## app-reportar-error | Reportar un error o sugerir un cambio | app
Para reportar un error (glitch) de la aplicación o sugerir una mejora, escribe a contacto@jaliscocomovamos.org. Conviene describir qué estabas haciendo, en qué pantalla pasó y qué esperabas que ocurriera.

## app-secciones | Secciones de la app | app
La app tiene cuatro pestañas abajo: Consultas (resultados de las encuestas), Encuestas (cuestionarios que puedes contestar), JCV (quiénes son, contacto y donaciones) y Perfil (tu cuenta, aviso de privacidad y cerrar sesión). Este asistente es el botón flotante de chat.

## app-que-preguntar | Qué le puedes preguntar al asistente | app
Puedes preguntarme, por ejemplo: qué es Jalisco Cómo Vamos; cómo donar; cómo iniciar sesión o qué correo necesito; cómo contestar una encuesta; cómo ver los resultados de una pregunta en Consultas; qué datos tuyos guarda la app; y resultados de la Encuesta de Bienestar de Jóvenes AMG 2026 por tema (salud, seguridad, transporte, educación y trabajo, hogar y familia, comunidad, tiempo libre, bienestar subjetivo). No puedo dar opiniones, predicciones ni datos personales de nadie.

## app-iniciar-sesion | Iniciar sesión | app
Para contestar encuestas necesitas iniciar sesión con tu correo institucional @tec.mx. La app te envía un código de verificación a ese correo; escríbelo en la pantalla "Código de verificación". Si no lo ves, revisa la carpeta de correo no deseado o toca "Reenviar código". Sin iniciar sesión puedes entrar como invitado y consultar resultados.

## app-donar | Cómo donar | app
Para donar: ve a la pestaña JCV y toca el botón "Donar". La pantalla Donaciones te avisa que saldrás de la app; al tocar "Donar" se abre en tu navegador la página de pago de Stripe, donde completas el pago. La donación es voluntaria y no afecta tu participación en las encuestas. Stripe confirma el pago en su propia página al terminar; si tienes dudas sobre una donación, escribe a contacto@jaliscocomovamos.org.

## app-donaciones-datos | La app no muestra montos de donaciones | app
La app no registra ni muestra cuánto dinero han donado las personas ni los totales de donativos. Esa información no está disponible en el asistente.

## app-encuestas | Encuestas dentro de la app | app
En la pestaña Encuestas aparecen las encuestas publicadas para tu grupo. La mini encuesta "Bienestar de estudiantes del Tec 2026" usa algunas preguntas de la Encuesta de Bienestar de Jóvenes de JCV (satisfacción con la vida, felicidad, salud, salud mental, uso de chatbots de IA y medio de transporte, entre otras) y toma unos 3 minutos. Cada encuesta muestra cuántas preguntas tiene y su fecha de cierre. Toca "Comenzar" para empezar.

## app-contestar | Cómo contestar una encuesta | app
Entra a la pestaña Encuestas, elige la encuesta, toca "Comenzar", responde pregunta por pregunta, revisa en la pantalla de confirmación y envía. Necesitas haber iniciado sesión con tu correo @tec.mx, y la encuesta debe estar abierta y asignada a tu grupo. Algunas preguntas son obligatorias.

## app-cambiar-respuestas | No se pueden cambiar las respuestas | app
Una vez enviada, tu respuesta no puede modificarse, y cada persona solo puede contestar una vez cada encuesta. Revisa tus respuestas en la pantalla de confirmación antes de enviar.

## app-anonimato | Tus respuestas son anónimas | app
Tu respuesta es anónima: no se vincula con tu identidad. La app guarda por separado quién ya contestó (solo para evitar que alguien conteste dos veces) y qué se contestó, sin relación entre ambas cosas. Nadie, ni siquiera quienes administran la app, puede ver respuestas individuales; solo se publican resultados agregados.

## app-cuando-resultados | Cuándo se muestran los resultados | app
Los resultados de una encuesta de la app se muestran de forma agregada, nunca individual, y solo cuando hay suficientes respuestas para que nadie pueda ser identificado (al menos 100). Mientras no se llegue a ese mínimo la app muestra "Aún no hay suficientes respuestas para mostrar este resultado". Tu respuesta individual nunca aparece en los resultados.

## app-privacidad | Qué datos tuyos guarda la app | app
La app solo recaba tu correo institucional @tec.mx, para verificar que eres estudiante del Tec y para evitar que contestes una encuesta más de una vez. Tus respuestas se guardan por separado y sin datos que permitan relacionarlas contigo. No se venden ni se comparten tus datos personales; se almacenan en un proveedor de nube (Supabase) que solo los guarda por cuenta del responsable, Jalisco Cómo Vamos. El detalle completo está en Perfil → Aviso de privacidad.

## app-evitar-informacion | Información que se pide | app
Para contestar encuestas solo se pide iniciar sesión con tu correo @tec.mx; no se piden otros datos personales. Sin iniciar sesión puedes usar la app como invitado para ver resultados. Algunas preguntas de las encuestas son obligatorias.

## app-eliminar-cuenta | Eliminar tu cuenta y derechos ARCO | app
La app no tiene por ahora un botón para eliminar la cuenta. Tienes derechos ARCO (acceso, rectificación, cancelación y oposición) y puedes revocar tu consentimiento escribiendo al correo indicado en Perfil → Aviso de privacidad. Para cerrar sesión usa el botón "Cerrar sesión" en Perfil.

## app-consultas-como | Cómo buscar resultados de una pregunta | app
En la pestaña Consultas: (1) elige la población: "Jóvenes AMG", "Tec" o "Comparar"; (2) elige un Tema; (3) elige la Pregunta; (4) opcionalmente filtra por Género y por Edad. Verás una gráfica de barras con el porcentaje de cada opción y cuántas personas respondieron. Abajo aparece la fuente de los datos.

## app-consultas-comparar | Comparar Tec contra jóvenes del AMG | app
"Comparar" en Consultas pone lado a lado los resultados de los jóvenes del AMG y de estudiantes del Tec que contestaron la mini encuesta en la app. Solo aparecen las preguntas que están en ambas encuestas. Los resultados del Tec se muestran cuando hay suficientes respuestas.

## datos-encuesta | Sobre la Encuesta de Bienestar de Jóvenes AMG 2026 | organizacion
Los resultados de Consultas vienen de la Encuesta de Bienestar de Jóvenes en el AMG 2026, de Jalisco Cómo Vamos, con levantamiento del 25 de julio al 24 de agosto de 2026. Son resultados de jóvenes del Área Metropolitana de Guadalajara en su conjunto, que se pueden filtrar por género (Hombre o Mujer) y por grupo de edad (15 a 19, 20 a 24 y 25 a 29 años). Los grupos con muy pocas personas no se publican.

## datos-alcance | Alcance de los datos disponibles | app
Los datos disponibles en el asistente son solo de la Encuesta de Bienestar de Jóvenes AMG 2026: no hay series de años anteriores, así que no se pueden calcular promedios multianuales ni cambios entre años; tampoco hay predicciones para años futuros. Los resultados no están desglosados por municipio, colonia ni escuela: son del AMG en conjunto, filtrables solo por género y edad. El asistente no da opiniones sobre qué municipio es mejor.

## datos-temas | Temas de la encuesta | organizacion
La Encuesta de Bienestar de Jóvenes AMG 2026 cubre ocho temas: Bienestar subjetivo, Educación y trabajo, Tiempo libre, Hogar y familia, Salud, Seguridad, Comunidad y Transporte.
