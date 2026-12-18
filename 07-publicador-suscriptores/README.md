# 07 · Publicador y suscriptores

## La idea
Un **publicador** envía un mensaje a un *tema* (topic) y varios **suscriptores** lo reciben sin que el publicador sepa quiénes son.

- Nodo Publication: [documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-publication-node)

## Cómo organizo los proyectos
- **Una aplicación por cada publicador.**
- **Una aplicación por cada suscriptor.**
- Cada aplicación con un **nombre distinto**, para poder importarlas en el Toolkit **sin pisar** otras anteriores.

```
Biblioteca_Publicador/
Biblioteca_SuscriptorA/
Biblioteca_SuscriptorB/
```

## Apuntes
- Así puedo desplegar, parar o cambiar un suscriptor sin tocar el resto.
