# Daedalus User Guide

This guide is for anyone who wants to build Spec 2 interfaces in Daedalus. We'll go through the designer window, build a small form together, look at the containers and settings, and finish with a few habits that save trouble later. If you haven't installed Daedalus yet, start with the [README](../README.md).

<p align="center">
  <img src="../images/designer.png" alt="The Daedalus designer editing an event registration form" width="760">
</p>

## Contents

1. [The idea in one minute](#1-the-idea-in-one-minute)
2. [Opening the designer](#2-opening-the-designer)
3. [The designer window](#3-the-designer-window)
4. [Your first form](#4-your-first-form)
5. [Moving, resizing and restructuring](#5-moving-resizing-and-restructuring)
6. [Choosing a container](#6-choosing-a-container)
7. [Properties, style and layout settings](#7-properties-style-and-layout-settings)
8. [Working with code](#8-working-with-code)
9. [The AI assistant](#9-the-ai-assistant)
10. [Guidelines](#10-guidelines)
11. [Troubleshooting](#11-troubleshooting)

---

## 1. The idea in one minute

In Spec 2, a presenter describes its interface in two methods:

- `initializePresenters` creates the widgets and sets them up;
- `defaultLayout` decides where they go.

Daedalus works with these two methods and leaves the rest of your class alone. It shows the presenter live on a canvas, and whatever you do there ends up as ordinary code in those methods.

The code always comes first. Each time the designer refreshes, it reads the class again, so an edit you make by hand appears on the canvas, and an edit on the canvas appears in the browser. Feel free to sketch a form with the mouse and polish it in code, or the other way round. You can switch back and forth as often as you like.

## 2. Opening the designer

Any subclass of `SpPresenter` with a `defaultLayout` method will do.

For a brand-new form, create the class in the system browser and give it an empty vertical box to start with:

```smalltalk
defaultLayout

	^ SpBoxLayout newTopToBottom
		  spacing: 5;
		  yourself
```

Keep the cascade (`spacing: 5; yourself`) even though the box is empty for now. That's where the designer adds new widgets.

There are two ways to open the class in the designer:

- **From the system browser:** right-click the class and pick **Open in Daedalus**. You'll only see this item on `SpPresenter` subclasses.
- **From a Playground:**

  ```smalltalk
  DaedalusApplication runOn: ContactFormPresenter.
  ```

The class you're editing is shown in the window title. You can have several designers open at once, one per class.

<p align="center">
  <img src="../images/empty-designer.png" alt="The designer opened on a new presenter with an empty layout" width="680">
</p>

## 3. The designer window

The window is split into four areas, with undo and redo buttons above them.

<p align="center">
  <img src="../images/window-layout.png" alt="Layout of the designer window: left tabs, canvas, property panel and code editor" width="520">
</p>

**Left tabs.**
- *Widgets* is the palette. Type in the field at the top to filter it.
- *Structure* shows your form as a tree of containers and widgets, with buttons to reorder, delete, add and wrap things.
- *AI* is the assistant. It's there when the `Daedalus-AI` package is loaded.

**Canvas.** This is a live instance of your presenter. Click a widget to select it, or click an empty spot inside a container to select the container. Selection outlines and resize handles are drawn on top, so the widgets themselves don't react to your clicks while you're designing.

**Right panel.** Settings for whatever you've selected. A widget gets the *Properties*, *Style* and *Layout* tabs; a container gets its *Layout* settings.

**Code area.** Two tabs, `defaultLayout` and `initializePresenters`, with the source of each method. When you select something, the lines that belong to it are highlighted.

Undo and redo cover every change to the form, in both methods. Use `Ctrl+Z` to undo and `Ctrl+Shift+Z` or `Ctrl+Y` to redo. The designer remembers the last 50 steps.

## 4. Your first form

Let's build a small contact form, starting from an empty presenter.

### Find a widget

The *Widgets* tab lists everything you can add. Type part of a name to narrow it down:

<p align="center">
  <img src="../images/palette-filter.png" alt="The widget palette filtered by the word text" width="180">
</p>

### Add widgets

Drag a widget from the palette onto the canvas. As you drag, a marker shows where it'll land: between two widgets in a box, in a free cell of a grid, or at an exact spot in an absolute layout. If you just want it at the end of the form, double-click it in the palette instead.

Every new widget gets an instance variable with a default name (`label1`, `textInput1`, `button1`), a line in `initializePresenters` and a place in `defaultLayout`:

<p align="center">
  <img src="../images/first-widgets.png" alt="A label, a text input and a button added to the empty form; the button is selected" width="680">
</p>

### Name and set up the widgets

Select a widget, give it a proper name in the **Var** field, fill in its text on the *Properties* tab and press **Apply**. Add containers wherever you need them (more on that in [section 6](#6-choosing-a-container)). A few minutes later you'll have something like this:

<p align="center">
  <img src="../images/contact-form-designer.png" alt="The finished contact form in the designer, with the Send button selected" width="680">
</p>

### Run it

You don't need to close the designer. Just open the presenter the usual way:

```smalltalk
ContactFormPresenter new open.
```

<p align="center">
  <img src="../images/contact-form-running.png" alt="The contact form running as a normal Spec window" width="320">
</p>

There's nothing special about the result: it's a normal Spec class. Have a look at `initializePresenters` and `defaultLayout` in the browser to see what the designer wrote, then add behaviour in `connectPresenters` just as you would by hand.

## 5. Moving, resizing and restructuring

### Moving and resizing

Drag a selected widget to move it, inside its container or into another one. Drag one of the handles on its edge to resize it.

What resizing does depends on the container. In a box it sets a fixed width or height. In a grid it changes how many cells the widget spans. In a paned layout it moves the splitter. In an absolute layout it sets the size in pixels. If a size isn't possible, say the widget would cover another one in a grid, the preview turns red and nothing changes.

### The Structure tab

The tree is the most precise way to work, especially with deeply nested containers or widgets too small to hit with the mouse. Selecting something in the tree selects it on the canvas too, and vice versa. Here the horizontal box with the two buttons is selected, and its settings are on the right:

<p align="center">
  <img src="../images/container-layout.png" alt="The Structure tab with a horizontal box selected; the right panel shows the box settings" width="680">
</p>

| Button | What it does |
|---|---|
| **Up / Down** | Moves the selected item within its container |
| **Delete** | Takes the item out of `defaultLayout`. The instance variable and its line in `initializePresenters` stay, so you can put the widget back somewhere else or delete it by hand |
| **Add** | Adds an empty container of the kind chosen in the list, inside the selected container or after the selected widget |
| **Wrap** | Puts the selected item into a new container of the chosen kind |
| **Refresh** | Reads the class again, for example after you've edited it in the browser |

*Wrap* is how you'll usually reshape a form. Want two buttons side by side? Wrap the first one in a horizontal box and drag the second one next to it.

## 6. Choosing a container

Daedalus supports all the main Spec 2 layouts. Picking the right one matters more than any property you'll set afterwards.

| Container | Good for | Keep in mind |
|---|---|---|
| **Vertical / horizontal box** | Most forms: a column of fields, a row of buttons | Children can stretch or keep a fixed size |
| **Grid** | Label-and-field forms where the columns should line up | Each child sits in a cell and can span several |
| **Vertical / horizontal paned** | Two areas the user can resize, like a list and its details | Exactly two children |
| **Frame** | A titled group of related fields | Exactly one child |
| **Scroll** | Content that might not fit in the window | Exactly one child, so put a box inside |
| **Overlay** | Something on top of the content, like a badge or a hint | The first child is the content, the rest go on top |
| **Absolute layout** | The rare case that really needs exact pixel positions | Doesn't adapt to the window size |

### Box

The [event registration form](#daedalus-user-guide) at the top of this guide is a vertical box with two horizontal boxes inside: one centres the title, the other lines up the buttons on the right.

### Grid

A grid keeps labels and fields aligned without any nested boxes. In this form the second column stretches and the save button sits on the right of its cell. The grid is selected, so its spacing and stretching columns are shown on the right:

<p align="center">
  <img src="../images/container-grid.png" alt="An account settings form built as a grid; the grid is selected" width="620">
</p>

When you select a widget inside a grid, the *Layout* tab shows its cell and span. Change them there, or drag the handles to make the widget take up more cells:

<p align="center">
  <img src="../images/grid-cell-selected.png" alt="A text input in a grid with its cell and span on the Layout tab" width="620">
</p>

### Paned

A paned layout splits the space between exactly two children, with a splitter the user can drag. The slider position is either a fraction (`0.4`) or a size in pixels:

<p align="center">
  <img src="../images/container-paned.png" alt="A message list and a message text in a horizontal paned layout" width="620">
</p>

### Frame

A frame draws a border with a title around a single child. If you want several widgets in a frame, put a box in it first:

<p align="center">
  <img src="../images/container-frame.png" alt="A shipping address form with two titled frames; the first frame is selected" width="620">
</p>

### Scroll

A scroll lets its child be as big as it needs to be and adds scroll bars when the window is smaller. It works well for long lists of options:

<p align="center">
  <img src="../images/container-scroll.png" alt="A long list of notification checkboxes inside a scroll" width="620">
</p>

### Overlay

An overlay draws its other children on top of the first one. Each of them has a *Layout* tab where you choose its spot, the top right corner for example:

<p align="center">
  <img src="../images/container-overlay.png" alt="An inbox with a red badge label drawn over its top right corner" width="620">
</p>

### Absolute layout

Here every child has a position and size in pixels. Drag widgets to move them and drag the handles to resize them:

<p align="center">
  <img src="../images/container-absolute.png" alt="A splash screen with widgets at fixed pixel positions" width="620">
</p>

### Rules of thumb

- Start with a vertical box at the root. Most forms are just a column of rows.
- Once you have more than two or three "label: field" rows, switch to a grid. Lining them up with boxes gets fiddly fast.
- Leave the absolute layout for when nothing else works. Forms made of boxes and grids resize nicely and survive a different font or theme; pixel-based ones don't.
- Don't add a container only to group things visually. A frame does that, and gives the group a title too.

## 7. Properties, style and layout settings

Select a widget, change what you need in the right panel and press **Apply**. Nothing happens until you apply, so you can change several fields and they'll count as one undo step.

**Var** at the top is the instance variable name. Changing it renames the variable across the whole class with a regular refactoring, so any code that already uses it keeps working. If the name is already taken, the rename is refused.

### Properties

What you see on the *Properties* tab depends on the widget: the label for buttons and labels, a placeholder for inputs, items and the selected item for lists, combo boxes and button groups, min, max and value for sliders, and so on. Here's a group of radio buttons:

<p align="center">
  <img src="../images/properties-tab.png" alt="Properties of a radio button group: columns, items and the selected index" width="220">
</p>

### Style

The *Style* tab is the same for every widget: font size, bold and italic, text and background colour, border, width and height. Colours are hex codes like `#4F6BED`:

<p align="center">
  <img src="../images/style-tab.png" alt="Style of the Register button: white bold text on a blue background" width="680">
</p>

### Layout

The *Layout* tab is about how the widget sits in its parent. In a box that's whether it stretches, its padding and a fixed width or height. In a grid it's the cell and span, and in an absolute layout the position and size. You only see what makes sense for that particular parent:

<p align="center">
  <img src="../images/widget-layout-tab.png" alt="Layout settings of a text input inside a vertical box" width="680">
</p>

Select a container and the right panel shows its own settings instead (spacing, alignment, columns, splitter position), followed by how it sits in its own parent. There's an example in the [Structure tab](#the-structure-tab) picture above.

## 8. Working with code

Daedalus is meant to sit next to your code, not replace it.

### Editing code in the designer

At the bottom you'll find `defaultLayout` and `initializePresenters` in two tabs. Edit either one, press **Save**, and the canvas is rebuilt from your code. Some things are simply faster to type than to click: flipping a box's direction, reordering a long list of children, setting several properties at once.

When you select a widget, its lines light up in both tabs:

<p align="center">
  <img src="../images/code-initialize.png" alt="The initializePresenters tab with the lines of the selected email input highlighted" width="680">
</p>

### Editing in the browser

You can also change the class in the system browser while the designer is open. Press **Refresh** on the *Structure* tab to pick up your changes.

### Code the designer doesn't understand

Your `defaultLayout` might contain things the designer can't model: a layout built by a helper method, a conditional, a custom layout class. These show up in the tree as `<other>` followed by the start of the expression. In this dialog the two checkboxes come from a helper method, `self optionsBox`:

<p align="center">
  <img src="../images/other-node.png" alt="A dialog whose options box is built by a helper method and shown in the tree as other" width="620">
</p>

The designer won't touch that code. You can still edit everything around it, and your code stays exactly as you wrote it. To change that part itself, edit the helper method by hand.

### What the designer leaves alone

All the other methods of your class (`connectPresenters`, `initializeWindow:`, accessors, domain logic) are never changed. That's where you wire up actions and behaviour, as usual.

## 9. The AI assistant

The assistant turns a plain-language description into a form, or changes the form you have open. It comes with the `DaedalusAI` baseline (see the README).

### Setting it up

Open the **AI** tab and press **Settings**. Pick a provider, paste its API key and choose a model. **List models** asks the provider what's available. Changes take effect right away.

<p align="center">
  <img src="../images/ai-settings.png" alt="The AI settings window: provider, API key and model" width="400">
</p>

| Provider | Key | Environment variable |
|---|---|---|
| Google Gemini (default) | required | `GEMINI_API_KEY` |
| OpenAI | required | `OPENAI_API_KEY` |
| Anthropic Claude | required | `ANTHROPIC_API_KEY` |
| Groq | required | `GROQ_API_KEY` |
| OpenRouter | required | `OPENROUTER_API_KEY` |
| Ollama (local) | not needed | — |
| Other OpenAI-compatible server | depends on the server | — |

If you leave the key field empty, Daedalus reads the environment variable instead. On a shared machine that's the safer choice.

> **About your key.** A key typed into the settings is saved in the image. Before you hand the image to someone else, run `DdAiSettings forgetKeys`.

With Ollama or another local server, nothing leaves your computer.

### Using it

Type what you want and press **Generate**. The line under the status tells you which provider and model will answer.

<p align="center">
  <img src="../images/ai-panel.png" alt="The AI tab with a request typed in" width="680">
</p>

- **Creating a form.** On an empty presenter, describe the whole form.
- **Changing a form.** If the presenter already has widgets, just describe the change: *"put the buttons in one row"*, *"use a grid for the fields"*, *"add a phone field after the email."* The assistant sees your current form and sends back an updated version.
- **Starting over.** Tick **Start a new form** to ignore what's there. Since that replaces your form, Daedalus asks you to confirm first.

The result arrives as a single step, so one **Undo** gets your previous form back. The status area tells you how many attempts it took and mentions anything that had to be skipped.

### Example requests

A short request is enough to get a complete form. The assistant chooses the fields, placeholders and layout on its own:

> I need a feedback form.

<p align="center">
  <img src="../images/ai-feedback-form.png" alt="A feedback form generated from a one-line request" width="680">
</p>

The more precise the description, the closer the layout follows it:

> A mail client window: a list of messages on the left, the text of the selected message on the right, with a movable splitter between them. Above all of that, a row of buttons: Compose, Reply and Delete.

<p align="center">
  <img src="../images/ai-mail-client.png" alt="A mail client window with a button row and a paned list and text area" width="680">
</p>

It understands structure as well, not just a list of fields. A 3 by 3 board turns into a grid of buttons:

> A tic-tac-toe game: at the top a label saying whose turn it is, below it a 3 by 3 board of buttons, and at the bottom the score of the players and a New game button.

<p align="center">
  <img src="../images/ai-tic-tac-toe.png" alt="A tic-tac-toe board generated by the assistant" width="680">
</p>

And when you ask for a change, everything you didn't mention stays put. Here's the same game, with *Start a new form* left unticked:

> Move the score to the top, next to the label that says whose turn it is. Under the New game button, add a checkbox Play against the computer.

<p align="center">
  <img src="../images/ai-tic-tac-toe-changed.png" alt="The tic-tac-toe form after the change: score at the top, a new checkbox at the bottom" width="680">
</p>

### Getting good results

- Name the fields and buttons. "Name, email, message, Send" gets you further than "a contact form".
- If the arrangement matters, say so: "in two columns", "buttons on the right", "list on the left, details on the right".
- When editing an existing form, ask for one change at a time.
- Widget texts follow the language you write in, unless you ask for a different one.
- Think of the result as a draft. Check the variable names, properties and sizes, and tweak them in the right panel.
- The assistant only builds the interface. What a button actually does is still up to you, in `connectPresenters`.

## 10. Guidelines

A few habits that make life with the designer easier.

**Keep your code under version control.** Daedalus compiles methods into your class as you go. Commit with Iceberg before a big reshuffle, and you can always get back, even past the 50 undo steps.

**Name widgets straight away.** A week from now, `button1` and `textInput2` won't tell you anything. Rename them in **Var** as soon as you add them, while the form is still small. Renaming later is safe too, since it's a real refactoring, but it's easier early on.

**Structure first, details later.** Settle the containers and the order of widgets before you spend time on colours and sizes. Restructuring is much easier while the form is still plain.

**Keep logic out of the layout.** The designer owns `initializePresenters` and `defaultLayout`. Event handlers, validation and data binding go in `connectPresenters` and other methods, and then the designer and your code never step on each other's toes.

**Split big forms.** If a form grows beyond a screen or two, move parts of it into their own presenter classes and design each one in its own window.

**Hand-written code is fine.** If something is easier to say in code, like a layout built in a loop, just write it. The designer will show it as `<other>` and leave it alone.

**Check it in a real window now and then.** The canvas shows the real presenter, but inside the designer. Every so often run `MyFormPresenter new open` to see it at its actual size and with its actual behaviour.

## 11. Troubleshooting

**There's no "Open in Daedalus" in the menu.** The class has to inherit from `SpPresenter`. Also make sure the `Daedalus` package is loaded.

**The designer won't open on a new class.** The class needs a `defaultLayout` method. Add the starting layout from [section 2](#2-opening-the-designer).

**New widgets don't show up in the layout.** Check that `defaultLayout` is a cascade ending in `yourself`, like the starting layout in [section 2](#2-opening-the-designer). With a bare `^ SpBoxLayout newTopToBottom` the designer has nowhere to put the widget.

**The canvas shows an error or stays empty.** Most likely the presenter can't open on its own, for example because `initializePresenters` uses a variable that isn't set. Run `MyFormPresenter new open` to see the error, fix it in the browser and press **Refresh**.

**My change in the code area wasn't applied.** Code that doesn't compile isn't saved. Fix the error and press **Save** again.

**Part of my layout is shown as `<other>` and I can't edit it on the canvas.** The designer doesn't recognise that expression, which is normal for custom code. Edit that part by hand, or rewrite it with standard Spec 2 layouts if you'd like to design it visually.

**The AI tab is empty.** Load the `DaedalusAI` baseline.

**The assistant says "No API key".** Enter a key in **Settings**, or set the provider's environment variable and restart Pharo so it picks it up.

**The assistant didn't make what I wanted.** Press **Undo**, be more specific and try again. Asking for small changes on top of a decent draft usually works better than repeating the whole description.

**I need to go back further than undo allows.** Use the Iceberg history for the class, or the method versions in the system browser.
