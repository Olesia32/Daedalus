"
I am the property descriptor for time picker widgets. I extend the common style fields with inputs for hour, minutes, button labels,
and the two theme colours.

### Hierarchy
`Object`
`DdPropertyDescriptor`
`DdBasePresenterPropertyDescriptor`
`DdTimePickerPropertyDescriptor` (this is me)

### Instance Variables
- _hourInput_: `SpTextInputFieldPresenter` — edits the hour (0–23)
- _minutesInput_: `SpTextInputFieldPresenter` — edits the minutes (0–59)
- _okLabelInput_: `SpTextInputFieldPresenter` — edits the confirm button label
- _cancelLabelInput_: `SpTextInputFieldPresenter` — edits the cancel button label
- _mainColorInput_: `SpTextInputFieldPresenter` — edits the primary theme colour
- _additionColorInput_: `SpTextInputFieldPresenter` — edits the secondary theme colour
"
Class {
	#name : 'DdTimePickerPropertyDescriptor',
	#superclass : 'DdBasePresenterPropertyDescriptor',
	#instVars : [
		'hourInput',
		'minutesInput',
		'okLabelInput',
		'cancelLabelInput',
		'additionColorInput',
		'mainColorInput'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'adding' }
DdTimePickerPropertyDescriptor >> addSpecificFieldsTo: aPanel for: aPresenter [
	"Each field shows the presenter's current value; a value the presenter does not have leaves
	the field empty (an empty text, never nil - collectPropertiesWithVarName: reads them all)."

	| show |
	hourInput := SpTextInputFieldPresenter new.
	minutesInput := SpTextInputFieldPresenter new.
	okLabelInput := SpTextInputFieldPresenter new.
	cancelLabelInput := SpTextInputFieldPresenter new.
	mainColorInput := SpTextInputFieldPresenter new.
	additionColorInput := SpTextInputFieldPresenter new.
	show := [ :input :valueBlock |
		[ valueBlock value ifNotNil: [ :value | input text: value asString ] ]
			on: Error
			do: [ ] ].
	show value: hourInput value: [ aPresenter hour ].
	show value: minutesInput value: [ aPresenter minutes ].
	show value: okLabelInput value: [ aPresenter okButtonLabel ].
	show value: cancelLabelInput value: [ aPresenter cancelButtonLabel ].
	show value: mainColorInput value: [ aPresenter color ].
	show value: additionColorInput value: [ aPresenter additionColor ].
	aPanel
		add: (self rowFor: 'Hour (0-23)' input: hourInput) expand: false;
		add: (self rowFor: 'Minutes (0-59)' input: minutesInput) expand: false;
		add: (self rowFor: 'Ok label' input: okLabelInput) expand: false;
		add: (self rowFor: 'Cancel label' input: cancelLabelInput) expand: false;
		add: (self rowFor: 'Main color' input: mainColorInput) expand: false;
		add: (self rowFor: 'Addition color' input: additionColorInput) expand: false

]

{ #category : 'collecting' }
DdTimePickerPropertyDescriptor >> collectPropertiesWithVarName: varName [

	| result |
	result := super collectPropertiesWithVarName: varName.

	hourInput text ifNotEmpty: [ :v |
			result add: (DdKeywordProperties new
					 varName: varName;
					 selector: 'hour:';
					 value: v asInteger;
					 yourself) ].

	minutesInput text ifNotEmpty: [ :v |
			result add: (DdKeywordProperties new
					 varName: varName;
					 selector: 'minutes:';
					 value: v asInteger;
					 yourself) ].

	okLabelInput text ifNotEmpty: [ :v |
			result add: (DdKeywordProperties new
					 varName: varName;
					 selector: 'okButtonLabel:';
					 value: v;
					 yourself) ].

	cancelLabelInput text ifNotEmpty: [ :v |
			result add: (DdKeywordProperties new
					 varName: varName;
					 selector: 'cancelButtonLabel:';
					 value: v;
					 yourself) ].
	mainColorInput text ifNotEmpty: [ :v |
			result add: (DdKeywordProperties new
					 varName: varName;
					 selector: 'color:';
					 value: v;
					 yourself) ].
	additionColorInput text ifNotEmpty: [ :v |
			result add: (DdKeywordProperties new
					 varName: varName;
					 selector: 'additionColor:';
					 value: v;
					 yourself) ].

	^ result
]

{ #category : 'colors' }
DdTimePickerPropertyDescriptor >> isColorInput: anInput [

	^ (super isColorInput: anInput) or: [
		  anInput notNil and: [ anInput == mainColorInput or: [ anInput == additionColorInput ] ] ]

]
