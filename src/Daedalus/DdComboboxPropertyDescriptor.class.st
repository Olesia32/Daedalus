"
I am the property descriptor for combobox widgets. I extend the common style fields with an items list, add/remove buttons, and a selected-index input.

### Hierarchy
`Object`
`DdPropertyDescriptor`
`DdBasePresenterPropertyDescriptor`
`DdComboboxPropertyDescriptor` (this is me)

### Instance Variables
- _itemsList_: `SpListPresenter` — displays the current list of items
- _addItemInput_: `SpTextInputFieldPresenter` — input for a new item
- _addItemButton_: `SpButtonPresenter` — adds the typed item to the list
- _removeItemButton_: `SpButtonPresenter` — removes the selected item
- _selectedIndexInput_: `SpTextInputFieldPresenter` — edits the pre-selected index
"
Class {
	#name : 'DdComboboxPropertyDescriptor',
	#superclass : 'DdItemsPropertyDescriptor',
	#instVars : [
		'selectedIndexInput'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'adding' }
DdComboboxPropertyDescriptor >> addSpecificFieldsTo: aPanel for: aPresenter [

	self addItemsFieldsTo: aPanel for: aPresenter.
	[ itemsList items: aPresenter allItems asOrderedCollection ] on: Error do: [ ].
	itemsList propertyAt: #ddHadItems put: itemsList items notEmpty.
	selectedIndexInput := SpTextInputFieldPresenter new.
	[ selectedIndexInput text: aPresenter selectedIndex asString ] on: Error do: [ ].
	aPanel add: (self rowFor: 'Selected index' input: selectedIndexInput) expand: false

]

{ #category : 'collecting' }
DdComboboxPropertyDescriptor >> collectPropertiesWithVarName: varName [
	"selectIndex: is collected before items: so that, inserted one after the other right after the
	assignment, the code sets the items first - setting them later would drop the selection."

	| result |
	result := super collectPropertiesWithVarName: varName.
	selectedIndexInput text asString trim ifNotEmpty: [ :text |
		result add: (DdKeywordProperties new
				 varName: varName;
				 selector: 'selectIndex:';
				 value: text asInteger;
				 yourself) ].
	self collectItemsPropertiesWith: varName into: result.
	^ result

]
