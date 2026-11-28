"
I am the property descriptor for progress bar widgets. I extend the common style panel with a numeric value input (0–100).

### Hierarchy
`Object`
`DdPropertyDescriptor`
`DdBasePresenterPropertyDescriptor`
`DdProgressBarPropertyDescriptor` (this is me)

### Instance Variables
- _valueInput_: `SpTextInputFieldPresenter` — edits the current progress value
"
Class {
	#name : 'DdProgressBarPropertyDescriptor',
	#superclass : 'DdBasePresenterPropertyDescriptor',
	#instVars : [
		'valueInput'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'building' }
DdProgressBarPropertyDescriptor >> buildPanelFor: aPresenter [
	"Value is shown in percent; the bar keeps a fraction (fixedAt: 0..1)."

	| panel core value |
	valueInput := SpTextInputFieldPresenter new.
	core := self innermostOf: aPresenter kindOf: SpProgressBarPresenter.
	value := [ core value ] on: Error do: [ nil ].
	value isNumber ifTrue: [ valueInput text: (value * 100) rounded asString ].
	panel := super buildPanelFor: aPresenter.
	panel layout add: (self rowFor: 'Value (0-100)' input: valueInput) expand: false.
	^ panel

]

{ #category : 'collecting' }
DdProgressBarPropertyDescriptor >> collectPropertiesWithVarName: varName [

	| result |
	result := super collectPropertiesWithVarName: varName.
	valueInput text asString trim ifNotEmpty: [ :text |
		| number |
		number := [ text asNumber ] on: Error do: [ nil ].
		number isNumber ifTrue: [
			result add: (DdKeywordProperties new
					 varName: varName;
					 selector: 'fixedAt:';
					 value: ((number max: 0) min: 100) / 100.0;
					 yourself) ] ].
	^ result

]
