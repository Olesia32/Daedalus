<h1 align="center">Daedalus</h1>

<p align="center">
  <b>A visual interface designer for Spec 2 in Pharo</b><br>
  Draw your presenter, and the designer writes the Smalltalk code for it.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Pharo-13-blue" alt="Pharo 13">
  <img src="https://img.shields.io/badge/Spec-2-orange" alt="Spec 2">
  <img src="https://img.shields.io/badge/status-research-green" alt="Status: research">
  <img src="https://img.shields.io/badge/license-MIT-lightgrey" alt="License: MIT">
</p>

<p align="center">
  <img src="images/designer.png" alt="The Daedalus designer editing a registration form" width="760">
</p>

---

Building a Spec 2 interface by hand is a loop: edit `initializePresenters` and `defaultLayout`, open the presenter, look at it, go back to the code. For a small form that's fine. Once you have nested boxes, a grid and a couple of splitters, it gets tedious.

With Daedalus you build the same interface on a live canvas. Drag components in, arrange them in layouts, set their properties in a panel, and every change lands in your presenter class as ordinary Smalltalk code. There's no separate file format and no hidden generated classes. Close the designer and you're left with a plain `SpPresenter` subclass that you can keep editing by hand. To run it, an image needs only [SpecComponentsLibrary](https://github.com/Olesia32/pharo-spec-components) (the palette components come from it), plus `Daedalus-AbsoluteLayout` if you use the absolute layout. The designer itself isn't needed.

## Highlights

- **A live canvas.** The preview is your real presenter running in the image, so what you see is what your users will get.
- **Drag and drop.** Drag components from the palette onto the canvas, move them between layouts, and resize them with handles.
- **Spec 2 layouts.** Supports box, paned, grid, absolute, scroll, overlay and frame layouts, and lets you nest them in any combination.
- **Code stays the source of truth.** Every edit changes `initializePresenters` and `defaultLayout` directly. You can also edit both methods in the designer's code area, and the canvas follows.
- **It respects hand-written code.** Code that the designer does not understand is kept as it is and shown in the structure tree as `<other>`.
- **Undo and redo** for every change to the form (`Ctrl+Z`, `Ctrl+Shift+Z` / `Ctrl+Y`).
- **A start window.** **Browse → Daedalus** creates a new form class for you or lets you pick an existing one.
- **Built into the browser.** Right-click any `SpPresenter` subclass in Calypso and choose **Open in Daedalus**.
- **Optional AI assistant.** Describe a form in plain words ("a feedback form with a rating") and the assistant builds it, or asks for a change to the current one. Works with Gemini, OpenAI, Anthropic Claude, Groq, OpenRouter, a local Ollama or any other OpenAI-compatible server.

## Installation

You need **Pharo 13**. Open a Playground and run:

```smalltalk
[ Metacello new
    baseline: 'Daedalus';
    repository: 'github://Olesia32/Daedalus:master/src';
    onConflictUseIncoming;
    load ]
    on: MCMergeOrLoadWarning
    do: [ :warning | warning load ]
```

This also loads [SpecComponentsLibrary](https://github.com/Olesia32/pharo-spec-components), which supplies the extra components in the palette (radio and checkbox groups, date and time pickers).

To add the AI assistant, also load the `DaedalusAI` baseline:

```smalltalk
[ Metacello new
    baseline: 'DaedalusAI';
    repository: 'github://Olesia32/Daedalus:master/src';
    onConflictUseIncoming;
    load ]
    on: MCMergeOrLoadWarning
    do: [ :warning | warning load ]
```

Without it the designer works as usual, and only the **AI** tab stays empty.

## Getting started

Once Daedalus is installed, choose **Browse → Daedalus** in the Pharo menu bar, pick **Create a new form**, type a class name and press **Create and open**. You get an empty form in the designer.

You can also open a presenter you already have: right-click it in the system browser and choose **Open in Daedalus**, or evaluate `DaedalusApplication runOn: MyPresenter`.

> **Not every presenter fits.** The designer works on presenters that open with a plain `new`, keep their layout in their own `defaultLayout`, and build it from Spec 2 layout classes around components stored in instance variables. Parts it doesn't understand (a layout from a helper method, `SpGridLayout build: […]`, string labels) are shown but stay read-only. A presenter that needs a model to open, or inherits `defaultLayout` from your own superclass, won't open at all in the current version. The details are in [What your presenter needs](docs/guide.md#3-what-your-presenter-needs).

Everything else is in the **[User Guide](docs/guide.md)**: a first form step by step, the designer window, layouts, properties, working with code, the AI assistant, and guidelines.

## Supported components

| Group | Components |
|---|---|
| Basic | Button, Label, Text Input, Text Area, Checkbox |
| Lists and choice | List, Combobox, Group of radiobuttons, Group of checkboxes |
| Values | Slider, Progress bar, Date picker, Time picker |
| Layouts | Vertical / horizontal box, Vertical / horizontal paned, Grid, Absolute layout, Scroll, Overlay, Frame |

## Repository layout

| Package | What it is |
|---|---|
| `Daedalus` | The designer itself |
| `Daedalus-AbsoluteLayout` | An absolute (pixel-position) layout for Spec 2, used by the designer and available to your presenters |
| `Daedalus-AI` | The optional AI assistant |
| `BaselineOfDaedalus`, `BaselineOfDaedalusAI` | Metacello baselines |

## Project status

Daedalus was developed as part of a master's thesis on visual programming tools for Pharo. It is a research project: it is usable for real forms, but expect rough edges.
