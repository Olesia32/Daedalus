"
I am the base class for descriptors that manage a list of items. I provide a reusable items list with add and remove buttons, and
a hook for subclasses to react when the item collection changes.

### Hierarchy
`Object`
`DdPropertyDescriptor`
`DdBasePresenterPropertyDescriptor`
`DdItemsPropertyDescriptor` (this is me)
"
Class {
	#name : 'DdItemsPropertyDescriptor',
	#superclass : 'DdBasePresenterPropertyDescriptor',
	#instVars : [
		'itemsList',
		'addItemInput',
		'addItemButton',
		'removeItemButton'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'adding' }
DdItemsPropertyDescriptor >> addItemsFieldsTo: arg1 for: arg2 [

	| tmp7 |
	itemsList := SpListPresenter new.
	itemsList
		display: self itemDisplayBlock;
		items: ([ OrderedCollection withAll: arg2 items ]
				 on: Error
				 do: [ OrderedCollection new ]).
	itemsList propertyAt: #ddHadItems put: itemsList items notEmpty.
	addItemInput := SpTextInputFieldPresenter new.
	addItemButton := SpButtonPresenter new.
	removeItemButton := SpButtonPresenter new.
	addItemButton
		label: 'Add';
		action: [
			| tmp1 tmp3 |
			tmp1 := addItemInput text.
			tmp1 ifNotEmpty: [
				tmp3 := OrderedCollection withAll: itemsList items.
				tmp3 add: tmp1.
				itemsList items: tmp3.
				addItemInput text: ''.
				self onItemsChanged: tmp3 asArray ] ].
	removeItemButton
		label: 'Remove';
		action: [
			| tmp4 tmp5 |
			tmp4 := itemsList selectedItem.
			tmp4 ifNotNil: [
				tmp5 := OrderedCollection withAll: itemsList items.
				tmp5 remove: tmp4 ifAbsent: [ ].
				itemsList items: tmp5.
				self onItemsChanged: tmp5 asArray ] ].
	arg1
		add: (self rowFor: 'Items' input: itemsList)
		withConstraints: [ :arg3 | arg3 height: 80 ];
		add: (self rowFor: 'New item' input: addItemInput) expand: false.
	tmp7 := SpBoxLayout newLeftToRight.
	tmp7
		spacing: 4;
		add: addItemButton;
		add: removeItemButton.
	arg1 add: tmp7 yourself expand: false

]

{ #category : 'collecting' }
DdItemsPropertyDescriptor >> collectItemsPropertiesWith: varName into: result [
	"items: for a non-empty list; a list that had items and was emptied removes the line."

	itemsList items
		ifEmpty: [
			(itemsList propertyAt: #ddHadItems ifAbsent: [ false ]) ifTrue: [
				result add: (DdRemoveProperties new
						 varName: varName;
						 selector: 'items:';
						 liveBlock: [ :presenter | presenter items: #(  ) ];
						 yourself) ] ]
		ifNotEmpty: [ :items |
			result add: (DdKeywordProperties new
					 varName: varName;
					 selector: 'items:';
					 value: items asArray;
					 yourself) ]

]

{ #category : 'accessing' }
DdItemsPropertyDescriptor >> itemDisplayBlock [
"Returns the block used to display each item in the list. Subclasses may override to customise the display string."

	^ [ :item | item printString ]
]

{ #category : 'updating' }
DdItemsPropertyDescriptor >> onItemsChanged: newItems [
"Called after the item collection changes. Empty by default; subclasses override to propagate the new list to dependent UI."

	
]
