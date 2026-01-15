# Yarará - Intérprete de Lenguaje Propio

Este proyecto consiste en un **traductor de tipo intérprete** desarrollado como Trabajo Final para la materia *Sintaxis y Semántica de los Lenguajes*.

El sistema toma como programa fuente un código escrito en un lenguaje original denominado **"Yarará"** y lo traduce a **Pascal**, lenguaje en el cual fue programado el intérprete.

## Características Técnicas

El intérprete realiza un análisis completo del código fuente a través de las siguientes fases:

* **Análisis Léxico:** Lee carácter por carácter e identifica patrones mediante Autómatas Finitos Determinísticos (AFD) para producir tokens de identificadores, constantes reales, cadenas y palabras reservadas.
* **Análisis Sintáctico:** Utiliza un algoritmo de analizador descendente predictivo no recursivo basado en un autómata *push-down* con reconocimiento por pila vacía.
* **Análisis Semántico:** Evalúa el árbol de derivación generado para controlar tipos de datos, realizar operaciones aritméticas/matriciales y gestionar errores en tiempo de ejecución como divisiones por cero.
* **Tabla de Análisis Sintáctico (TAS):** Se carga dinámicamente desde un archivo `.csv` a una matriz de punteros en memoria dinámica.

## El Lenguaje "Yarará"

El lenguaje soporta una sintaxis estructurada que incluye:
* **Declaración de Variables:** Soporta tipos reales y matrices.
* **Estructuras de Control:** Implementa condicionales (`Si...Entonces...Sino`) y bucles (`Mientras...Hacer`).
* **Operaciones Matriciales:** Incluye operadores específicos para matrices (como `+#`, `-#`, `*#`) y funciones de trasposición.

## Configuración y Uso

Para ejecutar el intérprete es necesario contar con los siguientes archivos de soporte:
1.  `tas.txt`: Archivo necesario para la carga de la tabla de análisis sintáctico.
2.  `arbol.txt`: Archivo donde se generará el árbol de derivación resultante.
3.  `codigo_fuente.txt`: Archivo con el código en lenguaje Yarará. Se adjuntan tres archivos de texto con programas de prueba.

### Instrucciones de ejecución:
1.  Definir la ruta del archivo fuente en la constante `DirFuente` dentro de la unidad `ManejoArchivo`.
    ```pascal
    const DirFuente = '.\nombre_de_tu_archivo.txt';
    ```
2.  Compilar y ejecutar el programa desde un entorno compatible con Pascal.

