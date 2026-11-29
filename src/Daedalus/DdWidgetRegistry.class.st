"
I am a class-side registry that enumerates all widget types available in the palette. I return a fixed array of
DdWidgetDescriptor instances, one per supported widget type.

### Hierarchy
`Object`
`DdWidgetRegistry` (this is me)

### Public API
- `DdWidgetRegistry class>>#all` — returns the full array of available widget descriptors

### Usage
```smalltalk
DdWidgetRegistry all do: [ :descriptor |
    Transcript showln: descriptor label ].
```
"
Class {
	#name : 'DdWidgetRegistry',
	#superclass : 'Object',
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'accessing' }
DdWidgetRegistry class >> all [

	^ {
		  (DdWidgetDescriptor new
			   label: 'Button'
			   presenter: SpButtonPresenter).

		  (DdWidgetDescriptor new
			   label: 'Label'
			   presenter: SpLabelPresenter).

		  (DdWidgetDescriptor new
			   label: 'Text Input'
			   presenter: TextInputPresenter).

		  (DdWidgetDescriptor new
			   label: 'Text Area'
			   presenter: SpTextPresenter).

		  (DdWidgetDescriptor new
			   label: 'List'
			   presenter: SpListPresenter).

		  (DdWidgetDescriptor new
			   label: 'Combobox'
			   presenter: ComboBoxPresenter).

		  (DdWidgetDescriptor new
			   label: 'Checkbox'
			   presenter: SpCheckBoxPresenter).

		  (DdWidgetDescriptor new
			   label: 'Group of radiobuttons'
			   presenter: RadioGroupPresenter).

		  (DdWidgetDescriptor new
			   label: 'Group of checkboxes'
			   presenter: CheckboxGroupPresenter).

		  (DdWidgetDescriptor new
			   label: 'Progress bar'
			   presenter: SpProgressBarPresenter).

		  (DdWidgetDescriptor new
			   label: 'Slider'
			   presenter: SpSliderPresenter).

		  (DdWidgetDescriptor new
			   label: 'Date picker'
			   presenter: SpDatePresenter).

		  (DdWidgetDescriptor new
			   label: 'Time picker'
			   presenter: TimePickerPresenter) }
]
