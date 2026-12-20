---
name: Instalador de Office SafeTech
description: El instalador con el mismo estilo Apple claro de safe-tech.cl, para instalar y activar Office sin miedo.
colors:
  fondo: "#F5F5F7"
  tarjeta: "#FFFFFF"
  bloque: "#F5F5F7"
  gris-boton: "#E8E8ED"
  gris-boton-hover: "#DCDCE1"
  linea: "#E5E5EA"
  linea-campo: "#D2D2D7"
  anillo-inactivo: "#86868B"
  texto: "#1D1D1F"
  texto-suave: "#424245"
  apagado: "#6E6E73"
  desactivado: "#A1A1A6"
  rojo: "#D70015"
  rojo-hover: "#B80012"
  rojo-texto: "#C4000F"
  verde: "#248A3D"
  verde-texto: "#1D7A3A"
  verde-tinte: "#E3F4E7"
  ambar-texto: "#A34E00"
  ambar-tinte: "#FFF4E0"
  azul-info: "#0066CC"
  azul-tinte: "#E5F0FC"
  whatsapp: "#25D366"
  whatsapp-tinta: "#052E16"
typography:
  display: { fontFamily: "Segoe UI Variable Display, Segoe UI", fontSize: "34px", fontWeight: 600 }
  headline: { fontFamily: "Segoe UI Variable Display, Segoe UI", fontSize: "28px", fontWeight: 600 }
  title: { fontFamily: "Segoe UI Variable Display, Segoe UI", fontSize: "22px", fontWeight: 600 }
  lead: { fontFamily: "Segoe UI Variable Text, Segoe UI", fontSize: "18px", fontWeight: 400, lineHeight: "27px" }
  body: { fontFamily: "Segoe UI Variable Text, Segoe UI", fontSize: "17px", fontWeight: 400, lineHeight: "26px" }
  small: { fontFamily: "Segoe UI Variable Text, Segoe UI", fontSize: "16px", fontWeight: 400, lineHeight: "22px" }
  field: { fontFamily: "Consolas, Segoe UI", fontSize: "21px", fontWeight: 400 }
rounded:
  campo: "14px"
  tarjeta: "20px"
  pagina: "22px"
  dialogo: "24px"
  pildora: "mitad del alto"
---

# Design System: Instalador de Office SafeTech

<!-- Desde 1.9.0 (2026-12-20). Antes (1.1.0 a 1.8.0) la app era oscura, con la metáfora del «comprobante timbrado»: talón rojo con perforación y sellos rotados. Ese diseño quedó en el historial de git. .impeccable/design.json todavía describe la paleta oscura antigua. Plataforma: WPF de escritorio; valores en DIP a escala 1. -->

## Idea

La app se ve como la tienda safe-tech.cl después del rediseño Apple de diciembre 2026: fondos planos y claros, letra del sistema, mucho aire, tarjetas blancas sin bordes y botones píldora. La referencia es `web/REGLAS_DISENO_TIENDA.md` del repo SafeTech (aprobada por Gonzalo); si algo de este archivo choca con esas reglas, mandan las reglas de la tienda.

Lo que no cambia por ser para personas con poca experiencia: texto base de 17 px, acciones de 56 px de alto, una sola acción roja por pantalla, SafeBOT con una frase arriba y WhatsApp siempre en el pie.

## Color

- **Fondo** `#F5F5F7` en la ventana; barra superior y pie en blanco con una línea fina `#E5E5EA`.
- **Tarjetas** blancas sin borde (datos, confirmación, avance, «¡Listo!», ventanas emergentes). Dentro de una tarjeta blanca, los bloques de apoyo son gris `#F5F5F7` (producto detectado, ID de instalación, detalles técnicos).
- **Texto** `#1D1D1F`; secundario `#424245`; notas `#6E6E73`.
- **Rojo** `#D70015` solo para la acción que hace avanzar (Instalar, Continuar, Comenzar, Siguiente, Abrir Word). El rojo de texto `#C4000F` es para enlaces, la palabra «Office/Microsoft» del recuadro del producto y el anillo de foco.
- **Negro = selección y «aquí estás»**: etapa actual, paso en curso (y su giro), barras de avance, opción elegida, paso actual del índice del tutorial.
- **Verde = hecho**: etapas y pasos terminados, casillas marcadas, código válido, etiqueta «Activado».
- **Ámbar = atención**: etiqueta «Pendiente», avisos («Mientras tanto», «Importante»), paso que falló. Fondos en tinte claro (`#FFF4E0`, `#FFF8EC`) y texto `#A34E00`.
- **Azul** solo en el ícono de ventanas de información o pregunta y en el ícono de «¿Cómo funciona?».
- **WhatsApp** verde solo para pedir ayuda humana.
- Sin degradados, sin sombras de color, sin modo oscuro.

## Forma y profundidad

- Botones píldora (radio = mitad del alto). Primario rojo sólido, hover `#B80012`. Secundario gris `#E8E8ED` sin borde, hover `#DCDCE1`. Al presionar, escala 0,97.
- Campos blancos con borde `#D2D2D7` de 1,5 px, esquina 14 px; con foco, borde negro de 2 px. Consolas 21 px para clave y código.
- Casillas: fila blanca con borde `#D2D2D7`; marcada, cuadro y borde verdes.
- Sombras: solo una muy suave bajo los boletos de la elección (negro 8 %) y bajo las ventanas emergentes (negro 18 %).
- Foco de teclado: anillo rojo de texto de 2 px separado 4 px del control, como `:focus-visible` en la web.

## Componentes con nombre

- **Boleto de elección** (`Ticket`): tarjeta blanca de 256 px; a la izquierda un recuadro gris `#F5F5F7` con «Office» en rojo de texto y el año (o 365) grande en negro; a la derecha nombre, dos beneficios con visto bueno verde y la píldora roja «Instalar …». Hover: sube 2 px y muestra borde gris.
- **Recuadro del producto**: la misma columna gris aparece en Datos, Confirmación, la tarjeta del reloj y «¡Listo!» (antes era el talón rojo).
- **Etiqueta de estado**: píldora plana. «Pendiente» en ámbar; «Instalado», «Activado», «Conectado» o «Limpio» en verde con visto bueno. Aparece con una escala corta (1,12 → 1).
- **Etapas**: tres círculos de 36 px; hecho = verde con visto bueno, actual = negro con número blanco, pendiente = contorno gris.
- **Ventana emergente**: tarjeta blanca de esquina 24 px, cuadro de ícono con tinte claro según el tipo, botones a la derecha (el primero, rojo).

## Do / Don't

- **Do** dejar un solo botón rojo por pantalla; lo demás, gris.
- **Do** usar negro para lo elegido y lo actual, verde para lo hecho y ámbar para avisos.
- **Do** escribir texto corrido a 17 px y ayudas a 16 px como mínimo.
- **Don't** volver al fondo azul noche, al talón rojo, a los degradados o a los sellos rotados.
- **Don't** usar mayúsculas forzadas: «Pendiente», «Activado», «Office».
- **Don't** usar fuentes que no vengan con Windows.
- **Don't** cambiar a SafeBOT: su dibujo y colores son los mismos de los videos.
