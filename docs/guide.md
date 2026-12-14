# Daedalus User Guide

This guide is for anyone who wants to build Spec 2 interfaces in Daedalus. We'll go through the designer window, build a small form together, look at the layouts and settings, and finish with a few habits that save trouble later. If you haven't installed Daedalus yet, start with the [README](../README.md).

<p align="center">
  <img src="../images/designer.png" alt="The Daedalus designer editing an event registration form" width="760">
</p>

## Contents

1. [The idea in one minute](#1-the-idea-in-one-minute)
2. [Opening the designer](#2-opening-the-designer)
3. [What your presenter needs](#3-what-your-presenter-needs)
4. [The designer window](#4-the-designer-window)
5. [Your first form](#5-your-first-form)
6. [Moving, resizing and restructuring](#6-moving-resizing-and-restructuring)
7. [Choosing a layout](#7-choosing-a-layout)
8. [Properties, style and layout settings](#8-properties-style-and-layout-settings)
9. [Working with code](#9-working-with-code)
10. [The AI assistant](#10-the-ai-assistant)
11. [Guidelines](#11-guidelines)
12. [Troubleshooting](#12-troubleshooting)

---

## 1. The idea in one minute

In Spec 2, a presenter describes its interface in two methods:

- `initializePresenters` creates the components and sets them up;
- `defaultLayout` decides where they go.

Daedalus works with these two methods and leaves the rest of your class alone. It shows the presenter live on a canvas, and whatever you do there ends up as ordinary code in those methods.

The code always comes first. Each time the designer refreshes, it reads the class again, so an edit you make by hand appears on the canvas, and an edit on the canvas appears in the browser. Feel free to sketch a form with the mouse and polish it in code, or the other way round. You can switch back and forth as often as you like.

## 2. Opening the designer

The easiest way in is the start window. In the menu bar at the top of Pharo, choose **Browse → Daedalus**. You get two choices:

- **Create a new form.** Type a class name (it has to start with a capital letter, like `ContactFormPresenter`) and a package (`DaedalusForms` unless you change it), then press **Create and open**. Daedalus creates an `SpPresenter` subclass with an empty `initializePresenters` and an empty vertical box in `defaultLayout`, and opens it in the designer. If the name is taken or not a valid class name, the line under the fields tells you why and the button stays disabled.
- **Edit an existing form.** A searchable list of every `SpPresenter` subclass in the image. Type part of a class or package name, then double-click the class or press **Open**.

There are two more ways to open a class you already have:

- **From the system browser:** right-click the class and pick **Open in Daedalus**. You'll only see this item on `SpPresenter` subclasses.
- **From a Playground:**

  ```smalltalk
  DaedalusApplication runOn: ContactFormPresenter.
  ```

The class you're editing is shown in the window title. You can have several designers open at once, one per class.

<p align="center">
  <img src="../images/empty-designer.png" alt="The designer opened on a new presenter with an empty layout" width="680">
</p>

## 3. What your presenter needs

A form created from the start window or the palette always fits the designer. An existing presenter, say one of the Spec demos or a class you wrote by hand, may only partly fit, or not at all. Here is what the designer expects.

**The presenter must open on its own.** The canvas is a real instance made with `MyPresenter new`. If the presenter only works after you give it a model (`MyPresenter on: aCustomer`) and `initializePresenters` uses that model, the designer stops with an error before the window opens. Support for such presenters is planned for a future version.

**The layout lives in `defaultLayout` of that very class.** It's an instance-side method that returns (`^`) the layout.
- No `defaultLayout` at all is fine. The designer adds `^ SpBoxLayout newTopToBottom` and you start from an empty column.
- A `defaultLayout` inherited from *your own* superclass isn't supported yet. The designer refuses to open with "*… has no defaultLayout of its own*". Override `defaultLayout` in the subclass, or open the superclass instead.
- A layout set with `self layout: …` inside `initializePresenters` is ignored by the designer, and at runtime it replaces `defaultLayout`, so whatever you build on the canvas never shows up. Move that layout into `defaultLayout`.

**Every component is an instance variable.** The designer manages a component when it's created in `initializePresenters`, stored in an instance variable, and that variable is put into the layout by name:

```smalltalk
initializePresenters

	nameLabel := self newLabel label: 'Name'.
	nameInput := self newTextInput.
	saveButton := self newButton label: 'Save'

defaultLayout

	^ SpBoxLayout newTopToBottom
		  add: nameLabel expand: false;
		  add: nameInput expand: false;
		  add: saveButton expand: false;
		  yourself
```

**The layout is built from Spec 2 layout classes.** The designer reads `SpBoxLayout`, `SpGridLayout`, `SpPanedLayout`, `SpFrameLayout`, `SpScrollableLayout`, `SpOverlayLayout` and `DdAbsoluteLayout`, nested as deep as you like. You can write them as a cascade ending in `yourself` (as above), as a bare `^ SpBoxLayout newTopToBottom`, or one statement per line (`box := SpBoxLayout newTopToBottom. box add: nameLabel. … ^ box`). The last form works, but the first change you make rewrites it as a single cascade.

Anything else in `defaultLayout` still shows on the canvas, but in the *Structure* tree it becomes a read-only `<other>` node. You can't select it, move it or change its settings in the designer. This happens to:

- a layout returned by a helper method: `^ self mainLayout`;
- a grid made with a builder block: `SpGridLayout build: [ :builder | … ]`;
- a string or a presenter created right in the layout: `add: 'Name:'`, `add: (self newButton label: 'OK'; yourself)`;
- conditionals, loops and layout classes the designer doesn't know.

Some parts of a form can be `<other>` with no harm, the designer works around them. If the root of the layout itself is `<other>`, though, there's nothing on the canvas to drop components into: a component added from the palette gets its variable and its line in `initializePresenters`, but no place in the layout.

**The Style tab needs styleable components.** Fonts, colours, borders and fixed sizes are features of the components from [SpecComponentsLibrary](https://github.com/Olesia32/pharo-spec-components). Components from the palette already are styleable: they're created as `PresenterDecorator wrap: SpButtonPresenter`. A plain `self newButton` isn't, and its *Style* tab shows a **Make styleable** button instead. That button rewrites the creation line into the decorated form. It can only do so when the line creates the component and nothing more. `okButton := self newButton.` is fine. `okButton := self newButton label: 'OK'.` is refused, so split it into `okButton := self newButton.` and `okButton label: 'OK'.` first.

**Your running application needs the same packages.** The code Daedalus writes uses `PresenterDecorator` from SpecComponentsLibrary for palette components, and `DdAbsoluteLayout` from `Daedalus-AbsoluteLayout` for absolute layouts. Any image that runs your forms needs those two loaded. The designer itself isn't needed at runtime.

## 4. The designer window

The window is split into four areas, with undo and redo buttons above them.

<p align="center">
  <img src="../images/window-layout.png" alt="Layout of the designer window: left tabs, canvas, property panel and code editor" width="520">
</p>

**Left tabs.**
- *Widgets* is the palette of components you can add. Type in the field at the top to filter it.
- *Structure* shows your form as a tree of layouts and components, with buttons to reorder, delete, add and wrap things.
- *AI* is the assistant. It's there when the `Daedalus-AI` package is loaded.

**Canvas.** This is a live instance of your presenter. Click a component to select it, or click an empty spot inside a layout to select the layout. Selection outlines and resize handles are drawn on top, so the components themselves don't react to your clicks while you're designing.

**Right panel.** Settings for whatever you've selected. A component gets the *Properties*, *Style* and *Layout* tabs; a layout gets its *Layout* settings.

**Code area.** Two tabs, `defaultLayout` and `initializePresenters`, with the source of each method. When you select something, the lines that belong to it are highlighted.

Undo and redo cover every change to the form, in both methods. Use `Ctrl+Z` to undo and `Ctrl+Shift+Z` or `Ctrl+Y` to redo. The designer remembers the last 50 steps.

## 5. Your first form

Let's build a small contact form. Open **Browse → Daedalus**, choose **Create a new form**, call the class `ContactFormPresenter` and press **Create and open**. You'll see an empty canvas.

### Find a component

The *Widgets* tab lists everything you can add. Type part of a name to narrow it down:

<p align="center">
  <img src="../images/palette-filter.png" alt="The component palette filtered by the word text" width="180">
</p>

### Add components

Drag a component from the palette onto the canvas. As you drag, a marker shows where it'll land: between two components in a box, in a free cell of a grid, or at an exact spot in an absolute layout. If you just want it at the end of the form, double-click it in the palette instead. It then goes after the last child of the outermost layout (into a new row if that layout is a grid, or to the top left corner in an absolute layout).

Every new component gets an instance variable named after the palette entry (`label1`, `textinput1`, `button1`), a line in `initializePresenters` and a place in `defaultLayout`:

<p align="center">
  <img src="../images/first-widgets.png" alt="A label, a text input and a button added to the empty form; the button is selected" width="680">
</p>

### Name and set up the components

Select a component, give it a proper name in the **Var** field, fill in its text on the *Properties* tab and press **Apply**. Add layouts wherever you need them (more on that in [section 7](#7-choosing-a-layout)). A few minutes later you'll have something like this:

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

## 6. Moving, resizing and restructuring

### Moving and resizing

Drag a selected component to move it, inside its layout or into another one. Drag one of the handles on its edge to resize it.

What resizing does depends on the layout. In a box it sets a fixed width or height. In a grid it changes how many cells the component spans. In a paned layout it moves the splitter. In an absolute layout it sets the size in pixels. If a size isn't possible, say the component would cover another one in a grid, the preview turns red and nothing changes.

### The Structure tab

The tree is the most precise way to work, especially with deeply nested layouts or components too small to hit with the mouse. Selecting something in the tree selects it on the canvas too, and vice versa. Here the horizontal box with the two buttons is selected, and its settings are on the right:

<p align="center">
  <img src="../images/container-layout.png" alt="The Structure tab with a horizontal box selected; the right panel shows the box settings" width="680">
</p>

| Button | What it does |
|---|---|
| **Up / Down** | Moves the selected item within its layout |
| **Delete** | Removes the item from `defaultLayout`. A deleted component also loses its lines in `initializePresenters` and its instance variable, unless another method (`connectPresenters`, say) still uses it. In that case it only leaves the layout, and the designer tells you so |
| **Add** | Adds an empty layout of the kind chosen in the list, inside the selected layout or after the selected component |
| **Wrap** | Puts the selected item into a new layout of the chosen kind |
| **Refresh** | Reads the class again, for example after you've edited it in the browser |

*Wrap* is how you'll usually reshape a form. Want two buttons side by side? Wrap the first one in a horizontal box and drag the second one next to it.

## 7. Choosing a layout

Daedalus supports most of the main Spec 2 layouts. Picking the right one matters more than any property you'll set afterwards.

| Layout | Good for | Keep in mind |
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

When you select a component inside a grid, the *Layout* tab shows its cell and span. Change them there, or drag the handles to make the component take up more cells:

<p align="center">
  <img src="../images/grid-cell-selected.png" alt="A text input in a grid with its cell and span on the Layout tab" width="620">
</p>

### Paned

A paned layout splits the space between exactly two children, with a splitter the user can drag. The slider position is either a fraction (`0.4`) or a size in pixels:

<p align="center">
  <img src="../images/container-paned.png" alt="A message list and a message text in a horizontal paned layout" width="620">
</p>

### Frame

A frame draws a border with a title around a single child. If you want several components in a frame, put a box in it first:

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

Here every child has a position and size in pixels. Drag components to move them and drag the handles to resize them:

<p align="center">
  <img src="../images/container-absolute.png" alt="A splash screen with components at fixed pixel positions" width="620">
</p>

### Rules of thumb

- Start with a vertical box at the root. Most forms are just a column of rows.
- Once you have more than two or three "label: field" rows, switch to a grid. Lining them up with boxes gets fiddly fast.
- Leave the absolute layout for when nothing else works. Forms made of boxes and grids resize nicely and survive a different font or theme; pixel-based ones don't.
- Don't add a layout only to group things visually. A frame does that, and gives the group a title too.

## 8. Properties, style and layout settings

Select a component, change what you need in the right panel and press **Apply**. Nothing happens until you apply. One **Apply** covers all three tabs, so you can change a label, a colour and the padding and apply them together.

**Var** at the top is the instance variable name. Changing it renames the variable across the whole class with a regular refactoring, so any code that already uses it keeps working. The new name has to be a valid variable name (starting with a lowercase letter) that the class doesn't use yet. Otherwise the rename is refused and the old name comes back.

### Properties

What you see on the *Properties* tab depends on the component: the label for buttons and labels, a placeholder for inputs, items and the selected item for lists, combo boxes and button groups, min, max and value for sliders, and so on. Here's a group of radio buttons:

<p align="center">
  <img src="../images/properties-tab.png" alt="Properties of a radio button group: columns, items and the selected index" width="220">
</p>

### Style

The *Style* tab is the same for every component: font size, bold and italic, text and background colour, border, width and height. Colours are hex codes like `#4F6BED`:

<p align="center">
  <img src="../images/style-tab.png" alt="Style of the Register button: white bold text on a blue background" width="680">
</p>

This works for every component added from the palette. A component your own code creates with `self newButton`, `self newTextInput` and so on has no style settings. Its *Style* tab shows a **Make styleable** button instead (see [section 3](#3-what-your-presenter-needs) for when that button can help).

### Layout

The *Layout* tab is about how the component sits in its parent. In a box that's whether it stretches, its padding and a fixed width or height. In a grid it's the cell and span, and in an absolute layout the position and size. You only see what makes sense for that particular parent:

<p align="center">
  <img src="../images/widget-layout-tab.png" alt="Layout settings of a text input inside a vertical box" width="680">
</p>

Select a layout and the right panel shows its own settings instead (spacing, alignment, columns, splitter position), followed by how it sits in its own parent. There's an example in the [Structure tab](#the-structure-tab) picture above.

## 9. Working with code

Daedalus is meant to sit next to your code, not replace it.

### Editing code in the designer

At the bottom you'll find `defaultLayout` and `initializePresenters` in two tabs. Edit either one, press **Save**, and the canvas is rebuilt from your code. Some things are simply faster to type than to click: flipping a box's direction, reordering a long list of children, setting several properties at once.

**Save** checks the code first. With a syntax error, a renamed method, or a capitalised name that doesn't exist (a class you mistyped, for example), nothing is saved and you're told why. If you use a lowercase name the class doesn't have, say a new `phoneInput`, the designer offers to add it as an instance variable. If you switch between the two tabs, or the designer is about to reload the code, while you have unsaved edits, it asks before throwing them away.

When you select a component, its lines light up in both tabs:

<p align="center">
  <img src="../images/code-initialize.png" alt="The initializePresenters tab with the lines of the selected email input highlighted" width="680">
</p>

### Editing in the browser

You can also change the class in the system browser while the designer is open. Press **Refresh** on the *Structure* tab to pick up your changes.

### Code the designer doesn't understand

Your `defaultLayout` might contain things the designer can't model: a layout built by a helper method, a builder block, a string label, a conditional, a custom layout class (the full list is in [section 3](#3-what-your-presenter-needs)). These show up in the tree as `<other>` followed by the start of the expression. In this dialog the two checkboxes come from a helper method, `self optionsBox`:

<p align="center">
  <img src="../images/other-node.png" alt="A dialog whose options box is built by a helper method and shown in the tree as other" width="620">
</p>

The designer won't touch that code. You can still edit everything around it, and your code stays exactly as you wrote it. To change that part itself, edit the helper method by hand.

### What the designer leaves alone

The designer writes only `initializePresenters` and `defaultLayout`, plus the instance variables of the components. Your other methods (`connectPresenters`, `initializeWindow:`, accessors, domain logic) change only when you rename a component in **Var**, since that rename is a refactoring that updates every use of the variable. Those methods are where you wire up actions and behaviour, as usual.

## 10. The AI assistant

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
- **Changing a form.** If the presenter already has components, just describe the change: *"put the buttons in one row"*, *"use a grid for the fields"*, *"add a phone field after the email."* The assistant sees your current form and sends back an updated version.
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
- Component texts follow the language you write in, unless you ask for a different one.
- Think of the result as a draft. Check the variable names, properties and sizes, and tweak them in the right panel.
- The assistant only builds the interface. What a button actually does is still up to you, in `connectPresenters`.

## 11. Guidelines

A few habits that make life with the designer easier.

**Keep your code under version control.** Daedalus compiles methods into your class as you go. Commit with Iceberg before a big reshuffle, and you can always get back, even past the 50 undo steps.

**Name components straight away.** A week from now, `button1` and `textinput2` won't tell you anything. Rename them in **Var** as soon as you add them, while the form is still small. Renaming later is safe too, since it's a real refactoring, but it's easier early on.

**Structure first, details later.** Settle the layouts and the order of components before you spend time on colours and sizes. Restructuring is much easier while the form is still plain.

**Keep logic out of the layout.** The designer owns `initializePresenters` and `defaultLayout`. Event handlers, validation and data binding go in `connectPresenters` and other methods, and then the designer and your code never step on each other's toes. In particular, don't call `self layout: …` from `initializePresenters`: it overrides `defaultLayout` and hides everything you build on the canvas.

**Split big forms.** If a form grows beyond a screen or two, move parts of it into their own presenter classes and design each one in its own window.

**Hand-written code is fine.** If something is easier to say in code, like a part of the layout built in a loop, just write it in a helper method and add it to a layout. The designer will show it as `<other>` and leave it alone. Keep the outermost layout a plain Spec 2 layout, though, so there's still somewhere to drop new components.

**Check it in a real window now and then.** The canvas shows the real presenter, but inside the designer. Every so often run `MyFormPresenter new open` to see it at its actual size and with its actual behaviour.

## 12. Troubleshooting

**There's no "Open in Daedalus" in the menu.** The class has to inherit from `SpPresenter`. Also make sure the `Daedalus` package is loaded. The same goes for **Browse → Daedalus** in the menu bar.

**The designer stops with an error before its window opens.** It creates the presenter with `MyFormPresenter new`, so the presenter has to work without a model or any other setup. Run `MyFormPresenter new open` to see the error and fix it in the browser. See [section 3](#3-what-your-presenter-needs).

**"… has no defaultLayout of its own".** The class inherits its layout from your own superclass. Override `defaultLayout` in this class, or open the superclass.

**A component I added doesn't appear on the canvas.** Check three things:
- `initializePresenters` doesn't call `self layout: …`, which would hide `defaultLayout`;
- the outermost layout isn't `<other>` (built by a helper method or `SpGridLayout build: […]`), because then the component only gets its line in `initializePresenters`;
- the layout you dropped it into can take another child (a paned layout holds two, a frame and a scroll one).

**The Style tab only shows a "Make styleable" button.** The component was created with `self newButton` or similar, not from the palette. Press the button. If the designer says it can't rewrite how the component is created, the creation line also sets properties. Split it into `x := self newButton.` and `x label: '…'.` in `initializePresenters`, and try again.

**My change in the code area wasn't applied.** Code with a syntax error or an unknown name isn't saved. The message tells you what's wrong. Fix it and press **Save** again.

**Part of my layout is shown as `<other>` and I can't edit it on the canvas.** The designer doesn't recognise that expression. That's normal for custom code. Edit that part by hand, or rewrite it with the layout classes listed in [section 3](#3-what-your-presenter-needs) if you'd like to design it visually.

**My form opens in Pharo but fails in another image.** That image is missing SpecComponentsLibrary (for `PresenterDecorator`) or `Daedalus-AbsoluteLayout` (for `DdAbsoluteLayout`). Load them there too.

**The AI tab is empty.** Load the `DaedalusAI` baseline.

**The assistant says "No API key".** Enter a key in **Settings**, or set the provider's environment variable and restart Pharo so it picks it up.

**The assistant didn't make what I wanted.** Press **Undo**, be more specific and try again. Asking for small changes on top of a decent draft usually works better than repeating the whole description.

**I need to go back further than undo allows.** Use the Iceberg history for the class.
