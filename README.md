# Muster

Addon de WoW Forever (cliente esES) que deja tu forma de jugar montada en cualquier aparato con un comando: coloca habilidades y macros, asigna las teclas del ratón o del mando y coloca la interfaz según la pantalla.

Antes se llamaba NagaPicaro. Ahora mismo trae el perfil del pícaro con un Razer Naga V2 Pro de 12 botones; la idea es añadir más clases y aparatos como perfiles.

Este repositorio es la carpeta del addon tal cual: se clona en `Interface/AddOns/Muster`.

## Instalar o actualizar

PC (Windows):

```
cd "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns"
git clone https://github.com/RGVylar/Muster.git
```

Steam Deck: lo mismo dentro de la carpeta `_forever_/Interface/AddOns` de Proton.

Para actualizar: `git pull` en la carpeta del addon y `/reload` en el juego.

Si tienes la carpeta antigua `NagaPicaro`, bórrala: los dos addons a la vez chocan.

## Comandos

`/muster`, `/mu` o `/naga` (el nombre antiguo sigue funcionando):

- `/muster`: coloca habilidades y macros (barra 1 normal y en sigilo, barra 5 = Shift, barra 6 = Alt) y asigna las teclas 1-9, 0, - y = (también ' y ¡ del teclado español).
- `/muster ui`: coloca las barras de Bartender4 como en el PC de casa.

## Teclas del Naga

Bloque central 3x4 = botones 1 a 12 (teclas 1..=). Shift + botón = barra izquierda; Alt + botón = barra derecha (venda, poción, piedra de hogar).

## Regla

Cualquier cambio, en el PC o en la Deck, se sube aquí y se baja en el otro. Así no hay dos versiones distintas.
