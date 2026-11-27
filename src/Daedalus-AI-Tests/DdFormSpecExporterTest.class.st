Class {
	#name : 'DdFormSpecExporterTest',
	#superclass : 'TestCase',
	#instVars : [
		'targetClass'
	],
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'helpers' }
DdFormSpecExporterTest >> export [
	^ DdFormSpecExporter descriptionOf: targetClass

]

{ #category : 'helpers' }
DdFormSpecExporterTest >> layout: aLayoutSource init: anInitSource [

	targetClass compile: 'defaultLayout' , String cr , String tab , '^ ' , aLayoutSource.
	targetClass compile: 'initializePresenters' , String cr , String tab , anInitSource

]

{ #category : 'helpers' }
DdFormSpecExporterTest >> root [
	^ self export at: 'root'

]

{ #category : 'running' }
DdFormSpecExporterTest >> setUp [

	super setUp.
	(Smalltalk globals at: #DdFormSpecExportTarget ifAbsent: [ nil ]) ifNotNil: [ :old |
		old removeFromSystem ].
	targetClass := (SpPresenter << #DdFormSpecExportTarget)
		               slots: { #title. #notes. #ok. #cancel. #group };
		               package: 'Daedalus-Tests';
		               install

]

{ #category : 'running' }
DdFormSpecExporterTest >> tearDown [

	targetClass ifNotNil: [ targetClass removeFromSystem ].
	super tearDown

]

{ #category : 'tests' }
DdFormSpecExporterTest >> testBoxPropsConstraintsAndWidgets [

	| root title notes |
	self
		layout: 'SpBoxLayout newTopToBottom spacing: 10; add: title expand: false; add: notes; yourself'
		init: 'title := PresenterDecorator wrap: SpLabelPresenter.
	title label: ''Hello''.
	notes := PresenterDecorator wrap: SpTextPresenter.
	notes text: ''x''; fontSize: 14.
	notes bold'.
	root := self root.
	self assert: (root at: 'layout') equals: 'box'.
	self assert: (root at: 'direction') equals: 'vertical'.
	self assert: ((root at: 'props') at: 'spacing') equals: 10.
	title := (root at: 'children') first.
	self assert: (title at: 'widget') equals: 'label'.
	self assert: (title at: 'name') equals: 'title'.
	self assert: ((title at: 'props') at: 'text') equals: 'Hello'.
	self assert: ((title at: 'constraints') at: 'expand') equals: false.
	notes := (root at: 'children') second.
	self assert: (notes at: 'widget') equals: 'textArea'.
	self deny: (notes includesKey: 'constraints').
	self assert: ((notes at: 'style') at: 'fontSize') equals: 14.
	self assert: ((notes at: 'style') at: 'bold') equals: true

]

{ #category : 'tests' }
DdFormSpecExporterTest >> testDescriptionOf [
	"Writes as json."

	| text |
	self
		layout: 'SpBoxLayout newTopToBottom add: ok; yourself'
		init: 'ok := PresenterDecorator wrap: SpButtonPresenter'.
	text := STONJSON toString: self export.
	self assert: ((STONJSON fromString: text) at: 'version') equals: 2

]

{ #category : 'tests' }
DdFormSpecExporterTest >> testGridCellsAndSpans [

	| children |
	self
		layout: 'SpGridLayout new add: ok atPoint: 1 @ 1; add: cancel atPoint: 2 @ 1 span: 2 @ 1; yourself'
		init: 'ok := PresenterDecorator wrap: SpButtonPresenter.
	cancel := PresenterDecorator wrap: SpButtonPresenter'.
	children := self root at: 'children'.
	self assert: ((children first at: 'constraints') at: 'cell') equals: #( 1 1 ).
	self deny: ((children first at: 'constraints') includesKey: 'span').
	self assert: ((children second at: 'constraints') at: 'cell') equals: #( 2 1 ).
	self assert: ((children second at: 'constraints') at: 'span') equals: #( 2 1 )

]

{ #category : 'tests' }
DdFormSpecExporterTest >> testGroupPropsWithLegacySelector [

	| props |
	self
		layout: 'SpBoxLayout newTopToBottom add: group; yourself'
		init: 'group := PresenterDecorator wrap: RadioGroupPresenter.
	group items: #( ''a'' ''b'' ); itemSelected: 2; columnCount: 3'.
	props := (self root at: 'children') first at: 'props'.
	self assert: (props at: 'items') equals: #( 'a' 'b' ).
	self assert: (props at: 'selected') equals: 2.
	self assert: (props at: 'columns') equals: 3

]

{ #category : 'tests' }
DdFormSpecExporterTest >> testLibraryWidgetsAreRecognised [

	self assert: (DdFormSpecSchema typeOfClassNamed: #LabelPresenter) equals: 'label'.
	self assert: (DdFormSpecSchema typeOfClassNamed: #CheckboxPresenter) equals: 'checkbox'.
	self assert: (DdFormSpecSchema typeOfClassNamed: #ButtonPresenter) equals: 'button'.
	self assert: (DdFormSpecSchema typeOfClassNamed: #NoSuchPresenterAnywhere) equals: 'other'.
	self assert: (DdFormSpecSchema typeOfClassNamed: nil) equals: 'other'

]

{ #category : 'tests' }
DdFormSpecExporterTest >> testNoDefaultLayout [

	self should: [ self export ] raise: DdFormSpecError

]

{ #category : 'tests' }
DdFormSpecExporterTest >> testOtherWaysToCreateAWidget [

	| children |
	self
		layout: 'SpBoxLayout newTopToBottom add: ok; add: cancel; yourself'
		init: 'ok := SpButtonPresenter new label: ''Go''; yourself.
	cancel := self newDropList'.
	children := self root at: 'children'.
	self assert: (children first at: 'widget') equals: 'button'.
	self assert: ((children first at: 'props') at: 'label') equals: 'Go'.
	self assert: (children second at: 'widget') equals: 'other'

]

{ #category : 'tests' }
DdFormSpecExporterTest >> testPanedAndFrame [

	| root frame |
	self
		layout: 'SpPanedLayout newLeftToRight positionOfSlider: 0.3; add: (SpFrameLayout new label: ''Box''; add: ok; yourself); add: cancel; yourself'
		init: 'ok := PresenterDecorator wrap: SpButtonPresenter.
	cancel := PresenterDecorator wrap: SpButtonPresenter'.
	root := self root.
	self assert: (root at: 'layout') equals: 'paned'.
	self assert: (root at: 'direction') equals: 'horizontal'.
	self assert: ((root at: 'props') at: 'positionOfSlider') equals: 0.3.
	frame := (root at: 'children') first.
	self assert: (frame at: 'layout') equals: 'frame'.
	self assert: ((frame at: 'props') at: 'label') equals: 'Box'.
	self assert: ((frame at: 'children') first at: 'name') equals: 'ok'

]

{ #category : 'tests' }
DdFormSpecExporterTest >> testUnreadableChildIsKeptAsCode [

	| children |
	self
		layout: 'SpBoxLayout newTopToBottom add: ok; add: self extraLayout; yourself'
		init: 'ok := PresenterDecorator wrap: SpButtonPresenter'.
	children := self root at: 'children'.
	self assert: (children second at: 'code') equals: 'add: (self extraLayout)'

]
