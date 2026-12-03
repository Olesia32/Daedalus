"
I am the abstract root of the property descriptor hierarchy. I declare the two operations every descriptor must support: building
a UI panel for a given presenter, and collecting the edited properties as a list of DdPresenterProperties objects ready to be
compiled into source code.

### Hierarchy
`Object`
`DdPropertyDescriptor` (this is me)

### Public API
- `DdPropertyDescriptor class>>#forPresenter:` — factory method; inspects the presenter's type and returns the matching concrete
  descriptor, or nil if the type is unknown
"
Class {
	#name : 'DdPropertyDescriptor',
	#superclass : 'Object',
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'instance creation' }
DdPropertyDescriptor class >> forPresenter: aPresenter [
	"Factory. aPresenter may be wrapped several times over (a PresenterDecorator around a library
	component that itself has a mainPresenter): the whole chain of mainPresenters is collected,
	library components are recognised by name at any level of it, plain Spec presenters by kind
	at the innermost one. Answers nil for unrecognised types."

	| chain names mainP |
	chain := OrderedCollection with: aPresenter.
	[
	(chain last respondsTo: #mainPresenter) and: [
		chain last mainPresenter notNil and: [
			(chain includes: chain last mainPresenter) not ] ] ] whileTrue: [
		chain add: chain last mainPresenter ].
	names := chain collect: [ :each | each class name ].

	(names includes: #RadioGroupPresenter) ifTrue: [
		^ DdRadioGroupPropertyDescriptor new ].
	(names includes: #CheckboxGroupPresenter) ifTrue: [
		^ DdCheckboxGroupPropertyDescriptor new ].
	(names includes: #ComboBoxPresenter) ifTrue: [
		^ DdComboboxPropertyDescriptor new ].
	(names includes: #TimePickerPresenter) ifTrue: [
		^ DdTimePickerPropertyDescriptor new ].
	(names includes: #PaginatedTablePresenter) ifTrue: [
		^ DdTablePropertyDescriptor new ].

	mainP := chain last.
	(mainP isKindOf: SpLabelPresenter) ifTrue: [
		^ DdLabelPropertyDescriptor new ].
	(mainP isKindOf: SpButtonPresenter) ifTrue: [
		^ DdButtonPropertyDescriptor new ].
	(mainP isKindOf: SpCheckBoxPresenter) ifTrue: [
		^ DdCheckboxPropertyDescriptor new ].
	(mainP isKindOf: SpTextInputFieldPresenter) ifTrue: [
		^ DdTextInputPropertyDescriptor new ].
	(mainP isKindOf: SpProgressBarPresenter) ifTrue: [
		^ DdProgressBarPropertyDescriptor new ].
	(mainP isKindOf: SpSliderPresenter) ifTrue: [
		^ DdSliderPropertyDescriptor new ].
	(mainP isKindOf: SpDatePresenter) ifTrue: [
		^ DdDatePickerPropertyDescriptor new ].
	(mainP isKindOf: SpListPresenter) ifTrue: [
		^ DdListPropertyDescriptor new ].
	(mainP isKindOf: SpTextPresenter) ifTrue: [
		^ DdTextAreaPropertyDescriptor new ].
	(mainP isKindOf: SpTablePresenter) ifTrue: [
		^ DdTablePropertyDescriptor new ].
	^ nil
]

{ #category : 'testing' }
DdPropertyDescriptor class >> isStyleable: aPresenter [
	"Styles (font, colours, border, size) live in BasePresenter: the library components and anything
	wrapped by PresenterDecorator. A plain Spec presenter has none of them."

	^ aPresenter isKindOf: BasePresenter

]

{ #category : 'building' }
DdPropertyDescriptor >> buildPanelFor: aPresenter [
	"Abstract. Subclasses build and return a SpPresenter populated with property input fields for the given presenter."

	^ self subclassResponsibility
]

{ #category : 'collecting' }
DdPropertyDescriptor >> collectPropertiesWithVarName: varName [
	"Abstract. Subclasses read their input fields and return a collection of DdPresenterProperties ready to patch and compile."

	^ self subclassResponsibility
]

{ #category : 'private' }
DdPropertyDescriptor >> innermostOf: aPresenter kindOf: aClass [
	"The presenter of kind aClass in the chain of mainPresenters of aPresenter (a PresenterDecorator
	wraps the real widget). aPresenter itself when there is none."

	| current seen |
	current := aPresenter.
	seen := IdentitySet new.
	[ current notNil and: [ (seen includes: current) not ] ] whileTrue: [
		(current isKindOf: aClass) ifTrue: [ ^ current ].
		seen add: current.
		current := (current respondsTo: #mainPresenter)
			           ifTrue: [ current mainPresenter ]
			           ifFalse: [ nil ] ].
	^ aPresenter

]

{ #category : 'collecting' }
DdPropertyDescriptor >> markApplied [
	"The fields now show what is in the code: what each one remembers as loaded (#ddLoaded,
	#ddHadItems) becomes its current value, so clearing it after this Apply removes the line."

	1 to: self class instSize do: [ :index |
		| each |
		each := self instVarAt: index.
		(each isKindOf: SpPresenter) ifTrue: [
			(each propertyAt: #ddLoaded ifAbsent: [ nil ]) ifNotNil: [
				each
					propertyAt: #ddLoaded
					put: ((each isKindOf: SpCheckBoxPresenter)
							 ifTrue: [ each state ]
							 ifFalse: [ each text asString ]) ].
			(each propertyAt: #ddHadItems ifAbsent: [ nil ]) ifNotNil: [
				each propertyAt: #ddHadItems put: each items notEmpty ] ] ]

]
