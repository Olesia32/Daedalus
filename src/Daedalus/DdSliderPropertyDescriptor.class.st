"
I am the property descriptor for slider widgets. I extend the common style fields with inputs for label, min, max, value, and quantum.

### Hierarchy
`Object`
`DdPropertyDescriptor`
`DdBasePresenterPropertyDescriptor`
`DdSliderPropertyDescriptor` (this is me)

### Instance Variables
- _labelInput_: `SpTextInputFieldPresenter` — edits the slider label
- _minInput_: `SpTextInputFieldPresenter` — edits the minimum value
- _maxInput_: `SpTextInputFieldPresenter` — edits the maximum value
- _valueInput_: `SpTextInputFieldPresenter` — edits the current value
- _quantumInput_: `SpTextInputFieldPresenter` — edits the step size
"
Class {
	#name : 'DdSliderPropertyDescriptor',
	#superclass : 'DdBasePresenterPropertyDescriptor',
	#instVars : [
		'minInput',
		'maxInput',
		'valueInput',
		'labelInput',
		'quantumInput'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'adding' }
DdSliderPropertyDescriptor >> addSpecificFieldsTo: arg1 for: arg2 [

	| tmp1 |
	tmp1 := [ :arg3 |
		        (arg3 isNil or: [
			         arg3 isString not and: [ arg3 isNumber not ] ])
			        ifTrue: [ '' ]
			        ifFalse: [ arg3 asString ] ].
	labelInput := SpTextInputFieldPresenter new.
	minInput := SpTextInputFieldPresenter new.
	maxInput := SpTextInputFieldPresenter new.
	valueInput := SpTextInputFieldPresenter new.
	quantumInput := SpTextInputFieldPresenter new.
	[ labelInput text: (tmp1 value: arg2 label) ]
		on: Error
		do: [ ].
	[ minInput text: (tmp1 value: arg2 min) ]
		on: Error
		do: [ ].
	[ maxInput text: (tmp1 value: arg2 max) ]
		on: Error
		do: [ ].
	[ valueInput text: (tmp1 value: arg2 value) ]
		on: Error
		do: [ ].
	[ quantumInput text: (tmp1 value: arg2 quantum) ]
		on: Error
		do: [ ].
	arg1
		add: (self rowFor: 'Label' input: labelInput) expand: false;
		add: (self rowFor: 'Min' input: minInput) expand: false;
		add: (self rowFor: 'Max' input: maxInput) expand: false;
		add: (self rowFor: 'Value' input: valueInput) expand: false;
		add: (self rowFor: 'Quantum' input: quantumInput) expand: false
]

{ #category : 'collecting' }
DdSliderPropertyDescriptor >> collectPropertiesWithVarName: varName [ 
    | result |
    result := super collectPropertiesWithVarName: varName.
    labelInput text ifNotEmpty: [ :v |
        result add: (DdKeywordProperties new
            varName: varName; selector: 'label:'; value: v; yourself) ].
    minInput text ifNotEmpty: [ :v |
        result add: (DdKeywordProperties new
            varName: varName; selector: 'min:'; value: v asNumber; yourself) ].
    maxInput text ifNotEmpty: [ :v |
        result add: (DdKeywordProperties new
            varName: varName; selector: 'max:'; value: v asNumber; yourself) ].
    valueInput text ifNotEmpty: [ :v |
        result add: (DdKeywordProperties new
            varName: varName; selector: 'value:'; value: v asNumber; yourself) ].
    quantumInput text ifNotEmpty: [ :v |
        result add: (DdKeywordProperties new
            varName: varName; selector: 'quantum:'; value: v asNumber; yourself) ].
    ^ result
]
