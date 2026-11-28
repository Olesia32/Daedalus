"
I am the base descriptor for group widgets (radio groups, checkbox groups). I manage title, column count, show-title and show-frame
toggles, items, and a selection sub-panel that subclasses must implement.

### Hierarchy
`Object`
`DdPropertyDescriptor`
`DdBasePresenterPropertyDescriptor`
`DdItemsPropertyDescriptor`
`DdGroupPropertyDescriptor` (this is me)

### Instance Variables
- _titleInput_: `SpTextInputFieldPresenter` — edits the group title
- _columnCountInput_: `SpTextInputFieldPresenter` — edits the column count
- _showTitleCheckbox_: `SpCheckBoxPresenter` — toggles title visibility
- _showFrameCheckbox_: `SpCheckBoxPresenter` — toggles frame visibility
"
Class {
	#name : 'DdGroupPropertyDescriptor',
	#superclass : 'DdItemsPropertyDescriptor',
	#instVars : [
		'titleInput',
		'columnCountInput',
		'showTitleCheckbox',
		'showFrameCheckbox'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'adding' }
DdGroupPropertyDescriptor >> addSelectionFieldsTo: aPanel for: aPresenter [ 
"Abstract. Subclasses add their selection UI fields to aPanel."

    ^ self subclassResponsibility
]

{ #category : 'adding' }
DdGroupPropertyDescriptor >> addSelectionPropertiesTo: result varName: varName [ 
"Abstract. Subclasses append selection-related DdPresenterProperties to result."

    ^ self subclassResponsibility
]

{ #category : 'adding' }
DdGroupPropertyDescriptor >> addSpecificFieldsTo: aPanel for: aPresenter [
	"The values come from the group itself, not from a PresenterDecorator around it (whose title is
	the window title)."

	| group |
	group := self innermostOf: aPresenter kindOf: AbstractSelectableGroupPresenter.
	titleInput := SpTextInputFieldPresenter new.
	columnCountInput := SpTextInputFieldPresenter new.
	showTitleCheckbox := SpCheckBoxPresenter new label: 'Show title'.
	showFrameCheckbox := SpCheckBoxPresenter new label: 'Show frame'.
	[ group title ifNotNil: [ :title | titleInput text: title asString ] ] on: Error do: [ ].
	[ columnCountInput text: group columnCount asString ] on: Error do: [ ].
	[ showTitleCheckbox state: group showTitle == true ] on: Error do: [ ].
	[ showFrameCheckbox state: group showFrame == true ] on: Error do: [ ].
	titleInput propertyAt: #ddLoaded put: titleInput text asString.
	showTitleCheckbox propertyAt: #ddLoaded put: showTitleCheckbox state.
	showFrameCheckbox propertyAt: #ddLoaded put: showFrameCheckbox state.
	aPanel
		add: (self rowFor: 'Title' input: titleInput) expand: false;
		add: (self rowFor: 'Columns' input: columnCountInput) expand: false;
		add: showTitleCheckbox expand: false;
		add: showFrameCheckbox expand: false.
	self addItemsFieldsTo: aPanel for: aPresenter.
	self addSelectionFieldsTo: aPanel for: aPresenter

]

{ #category : 'collecting' }
DdGroupPropertyDescriptor >> collectPropertiesWithVarName: varName [
	"title:, showTitle: and showFrame: only when they were changed (an untouched group keeps its
	default title instead of getting it written into the code)."

	| result |
	result := super collectPropertiesWithVarName: varName.
	(titleInput text asString trim ~= (titleInput propertyAt: #ddLoaded ifAbsent: [ '' ]) asString trim)
		ifTrue: [ titleInput text asString trim ifNotEmpty: [ :text |
		result add: (DdKeywordProperties new
				 varName: varName;
				 selector: 'title:';
				 value: text;
				 yourself) ] ].
	columnCountInput text asString trim ifNotEmpty: [ :text |
		result add: (DdKeywordProperties new
				 varName: varName;
				 selector: 'columnCount:';
				 value: text asInteger;
				 yourself) ].
	showTitleCheckbox state = (showTitleCheckbox propertyAt: #ddLoaded ifAbsent: [ nil ]) ifFalse: [
		result add: (DdKeywordProperties new
				 varName: varName;
				 selector: 'showTitle:';
				 value: showTitleCheckbox state;
				 yourself) ].
	showFrameCheckbox state = (showFrameCheckbox propertyAt: #ddLoaded ifAbsent: [ nil ]) ifFalse: [
		result add: (DdKeywordProperties new
				 varName: varName;
				 selector: 'showFrame:';
				 value: showFrameCheckbox state;
				 yourself) ].
	self collectItemsPropertiesWith: varName into: result.
	self addSelectionPropertiesTo: result varName: varName.
	^ result

]

{ #category : 'updating' }
DdGroupPropertyDescriptor >> onItemsChanged: newItems [ 
    "Hook called when the item collection changes. Empty by default; subclasses update dependent selection UI here."
]
