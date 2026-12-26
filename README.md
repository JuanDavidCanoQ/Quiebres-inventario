# Quiebres de inventario · Inventory stockouts

**ES** · Herramienta web que estima cuánto se dejó de vender cuando un producto se agotó y sugiere cuál reponer primero.

**En línea:** https://quiebres-inventario.vercel.app

![Quiebres de inventario en un portátil y un teléfono](imagenes/app/lamina-oscuro-es.webp)

- **Venta perdida:** calcula la venta normal solo con los días en que hubo inventario y la ajusta por día de la semana.
- **Reposición:** cruza la venta diaria, el plazo de entrega y los pedidos en camino, incluidos los atrasados.
- **Datos propios:** acepta una tabla pegada o un CSV. El cálculo corre en el navegador y los datos no se envían.
- **Salida:** Excel con fórmulas y CSV. Español e inglés.
- **Precisión:** en 12 semestres simulados, el total estimado quedó entre 6 % por debajo y 10 % por encima de la venta perdida verdadera. Por producto, el error fue de 21 a 30 %.
- El ejemplo es **Andarela, una empresa ficticia**. Sus productos, ventas e inventario son **datos sintéticos**, inventados desde cero.
- **Código a la vista:** [`codigo/`](codigo/) tiene el cálculo completo en SQL, con pruebas de calidad y un ejecutor en Python. Da el mismo resultado que la aplicación: 74.985 comparaciones, 0 diferencias.

`index.html` presenta la herramienta y `app/index.html` es la aplicación. HTML, CSS y JavaScript, sin frameworks.

**EN** · Web tool that estimates how much went unsold when a product ran out and suggests what to reorder first.

**Live:** https://quiebres-inventario.vercel.app/?lang=en

- **Lost sales:** normal sales are calculated only from days in stock and adjusted by day of the week.
- **Reordering:** combines daily sales, lead time and orders on the way, including late ones.
- **Your own data:** paste a table or open a CSV. The calculation runs in the browser and the data is never sent.
- **Output:** Excel with formulas, and CSV. Spanish and English.
- **Accuracy:** over 12 simulated half-year periods, the estimated total fell between 6% below and 10% above the true lost sales. By product, the error was 21 to 30%.
- The example is **Andarela, a fictional company**. Its products, sales and inventory are **synthetic data**, made up from scratch.
- **Code in view:** [`codigo/`](codigo/) holds the full calculation in SQL, with data quality tests and a Python runner. It matches the app: 74,985 comparisons, 0 differences.

`index.html` introduces the tool and `app/index.html` is the app. HTML, CSS and JavaScript, no frameworks.

© Juan David Cano · Todos los derechos reservados · All rights reserved
