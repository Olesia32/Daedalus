"
I am the property descriptor for date picker widgets. I extend the common style fields with a single date input in YYYY-MM-DD format.

### Hierarchy
`Object`
`DdPropertyDescriptor`
`DdBasePresenterPropertyDescriptor`
`DdDatePickerPropertyDescriptor` (this is me)

### Instance Variables
- _dateInput_: `SpTextInputFieldPresenter` — edits the selected date
"
Class {
	#name : 'DdDatePickerPropertyDescriptor',
	#superclass : 'DdBasePresenterPropertyDescriptor',
	#instVars : [
		'dateInput'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'adding' }
DdDatePickerPropertyDescriptor >> addSpecificFieldsTo: aPanel for: aPresenter [

	| picker |
	picker := self innermostOf: aPresenter kindOf: SpDatePresenter.
	dateInput := SpTextInputFieldPresenter new.
	[ picker date ifNotNil: [ :date |
			dateInput text: (date isString
					 ifTrue: [ date ]
					 ifFalse: [ date yyyymmdd ]) ] ] on: Error do: [ ].
	aPanel add: (self rowFor: 'Date (YYYY-MM-DD)' input: dateInput) expand: false

]

{ #category : 'adding' }
DdDatePickerPropertyDescriptor >> collectPropertiesWithVarName: varName [
	"date: gets a real Date, written as (Date year: .. month: .. day: ..)."

	| result parts date |
	result := super collectPropertiesWithVarName: varName.
	dateInput text asString trim ifNotEmpty: [ :text |
		parts := text substrings: '-'.
		date := (parts size = 3 and: [ parts allSatisfy: [ :each | each isAllDigits ] ])
			        ifTrue: [
				        [ Date year: parts first asInteger month: parts second asInteger day: parts third asInteger ]
					        on: Error
					        do: [ nil ] ]
			        ifFalse: [ nil ].
		date
			ifNil: [ self inform: 'The date must be YYYY-MM-DD, e.g. 2026-11-28' ]
			ifNotNil: [
				result add: (DdSourceKeywordProperties new
						 varName: varName;
						 selector: 'date:';
						 value: date;
						 source: '(Date year: ' , date year printString , ' month: '
							 , date monthIndex printString , ' day: ' , date dayOfMonth printString , ')';
						 yourself) ] ].
	^ result

]
