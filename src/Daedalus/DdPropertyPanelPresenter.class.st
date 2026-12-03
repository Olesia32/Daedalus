"
I am the property panel shown on the right side of the designer. When the user selects a widget on the canvas I display its editable
properties across two notebook tabs — Properties and Style — and provide an Apply button that compiles the changes back into the
edited presenter class.

### Hierarchy
`SpPresenter`
`DdPropertyPanelPresenter` (this is me)

### Instance Variables
- _targetPresenter_: `SpPresenter` — the top-level owner presenter
- _subPresenter_: `SpPresenter` — the directly selected widget presenter
- _editedClass_: `Class` — the presenter class being compiled into
- _canvas_: `DdCanvasPresenter` — used to trigger preview refresh
- _varNameInput_: `SpTextInputFieldPresenter` — displays and edits the variable name
- _descriptor_: `DdPropertyDescriptor` — the active property descriptor for the selection
- _applyButton_: `SpButtonPresenter` — triggers applyChanges
- _descriptorPanel_: `SpNotebookPresenter` — hosts Properties and Style tabs
"
Class {
	#name : 'DdPropertyPanelPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'targetPresenter',
		'subPresenter',
		'editedClass',
		'canvas',
		'varNameInput',
		'descriptor',
		'applyButton',
		'descriptorPanel',
		'layoutPagePresenter'
	],
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'layout' }
DdPropertyPanelPresenter >> applyChanges [
	"One Apply for the three tabs: the Properties and Style tabs first, then the Layout tab when it was
	changed (its own apply rebuilds the canvas and selects the widget again)."

	| layoutPage |
	layoutPage := self pendingLayoutPage.
	self applyPropertiesAndStyle ifFalse: [ ^ self ].
	descriptor ifNotNil: [ :each | each markApplied ].
	layoutPage ifNotNil: [ :page | page apply ]

]

{ #category : 'layout' }
DdPropertyPanelPresenter >> applyPropertiesAndStyle [
	"Renames the variable (after checking the new name), compiles the edited properties into
	initializePresenters and shows them on the canvas. After a rename everything shown from the class
	is rebuilt. Answers false when nothing may be applied (a refused name)."

	| propsList builder source varName newVarName needsRefresh renamed problem designer |
	descriptor ifNil: [ ^ true ].
	varName := self varNameForSubPresenter.
	varName ifNil: [ ^ true ].
	newVarName := varNameInput text trim.
	renamed := false.
	(newVarName notEmpty and: [ newVarName ~= varName ]) ifTrue: [
		problem := self validateNewVarName: newVarName.
		problem ifNotNil: [
			varNameInput text: varName.
			self inform: problem.
			^ false ].
		DdRenameVarService new renameIn: editedClass from: varName to: newVarName.
		varName := newVarName.
		renamed := true ].
	propsList := descriptor collectPropertiesWithVarName: varName.
	propsList ifNotEmpty: [
		builder := DdInitializeCodeBuilder new
			           presenterClass: editedClass
			           properties: propsList.
		source := builder generate.
		needsRefresh := (descriptor isKindOf: DdGroupPropertyDescriptor) or: [
			                descriptor isKindOf: DdComboboxPropertyDescriptor ].
		(editedClass compile: source)
			ifNil: [ self inform: 'Compilation error' ]
			ifNotNil: [
				renamed ifFalse: [
					SpNullApplication skipReset: true.
					[ propsList do: [ :props |
						[ props applyTo: subPresenter ] on: Error do: [ needsRefresh := true ] ] ]
						ensure: [ SpNullApplication skipReset: false ].
					needsRefresh ifTrue: [ canvas refreshPreview ] ] ] ].
	renamed ifTrue: [
		designer := canvas ifNotNil: [ :aCanvas | aCanvas designer ].
		designer ifNotNil: [
			designer resyncSelecting: varName.
			^ true ] ].
	self refreshCodeEditor.
	^ true

]

{ #category : 'accessing' }
DdPropertyPanelPresenter >> currentVarName [
    ^ varNameInput text trim
]

{ #category : 'layout' }
DdPropertyPanelPresenter >> defaultLayout [ 
    | layout |
    layout := SpBoxLayout newTopToBottom spacing: 6.
    layout
        add: (SpBoxLayout newLeftToRight
            spacing: 4;
            add: (SpLabelPresenter new label: 'Var:') width: 30;
            add: varNameInput;
            yourself) expand: false.
    descriptorPanel ifNotNil: [
        layout add: descriptorPanel expand: true ].
    layout add: applyButton expand: false.
    ^ layout yourself
]

{ #category : 'testing' }
DdPropertyPanelPresenter >> hasSameTargetAs: aSubPresenter [
    ^ subPresenter class == aSubPresenter class
]

{ #category : 'initialization' }
DdPropertyPanelPresenter >> initializePresenters [

	super initializePresenters.

	applyButton := self newButton.
	applyButton
		label: 'Apply';
		action: [ self applyChanges ].
	varNameInput := SpTextInputFieldPresenter new.
	descriptorPanel := SpNotebookPresenter new.
]

{ #category : 'styling' }
DdPropertyPanelPresenter >> isSimpleCreation: anExpression [
	"self newButton or SpButtonPresenter new: nothing would be lost by rewriting it."

	^ anExpression isMessage and: [
		  anExpression arguments isEmpty and: [ anExpression receiver isVariable ] ]

]

{ #category : 'layout' }
DdPropertyPanelPresenter >> layoutPage [
	"Content of the Layout tab: built by the designer from the selected widget's node. Kept, so that
	the panel's Apply also writes it."

	| designer path |
	designer := canvas ifNotNil: [ :aCanvas | aCanvas designer ].
	designer ifNil: [ ^ layoutPagePresenter := SpLabelPresenter new label: 'No layout information'; yourself ].
	path := designer selectedNodePath.
	path ifNil: [
		^ layoutPagePresenter := SpLabelPresenter new
			                         label: 'This widget is not placed by defaultLayout';
			                         yourself ].
	^ layoutPagePresenter := designer layoutPageForPath: path

]

{ #category : 'styling' }
DdPropertyPanelPresenter >> makeStyleable [
	"Rewrites 'var := self newButton' into 'var := PresenterDecorator wrap: SpButtonPresenter' - the form
	the palette uses - and rebuilds everything shown from the class."

	| varName source ast assignment designer |
	varName := self varNameForSubPresenter.
	varName ifNil: [ ^ self ].
	source := editedClass sourceCodeAt: #initializePresenters ifAbsent: [
		          ^ self inform: 'The class has no initializePresenters' ].
	ast := OCParser parseMethod: source.
	assignment := ast body statements
		              detect: [ :stmt | stmt isAssignment and: [ stmt variable name = varName ] ]
		              ifNone: [ ^ self inform: varName , ' is not created in initializePresenters' ].
	(self isSimpleCreation: assignment value) ifFalse: [
		^ self inform: 'The designer cannot rewrite how ' , varName , ' is created: '
			  , assignment value formattedCode ].
	assignment value replaceWith:
		(OCParser parseExpression: 'PresenterDecorator wrap: ' , subPresenter class name).
	(editedClass compile: ast formattedCode) ifNil: [ ^ self inform: 'Compilation error' ].
	designer := canvas ifNotNil: [ :aCanvas | aCanvas designer ].
	designer ifNotNil: [ designer resyncSelecting: varName ]

]

{ #category : 'styling' }
DdPropertyPanelPresenter >> notStyleablePage [

	^ SpPresenter new
		  layout: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: (SpLabelPresenter new label: 'A plain Spec widget has no style'; yourself) expand: false;
				   add: (SpLabelPresenter new label: 'properties (font, colours, border, size).'; yourself) expand: false;
				   add: (SpLabelPresenter new label: 'Make it styleable to set them.'; yourself) expand: false;
				   add: (SpButtonPresenter new
						    label: 'Make styleable';
						    action: [ self makeStyleable ];
						    yourself)
				   expand: false;
				   yourself);
		  yourself

]

{ #category : 'layout' }
DdPropertyPanelPresenter >> pendingLayoutPage [
	"The Layout page of the selected widget when something was changed in it, else nil."

	^ ((layoutPagePresenter isKindOf: DdLayoutPropertiesPresenter) and: [ layoutPagePresenter hasChanges ])
		  ifTrue: [ layoutPagePresenter ]
		  ifFalse: [ nil ]

]

{ #category : 'testing' }
DdPropertyPanelPresenter >> rebuildDescriptorPanel [
	"As before, but a widget without styles gets an explanation and a 'Make styleable' button in its
	Style tab. The Layout page of the previous selection is forgotten."

	| currentDescriptor currentPresenter |
	layoutPagePresenter := nil.
	subPresenter ifNil: [ ^ self ].
	currentPresenter := subPresenter.
	currentDescriptor := DdPropertyDescriptor forPresenter: currentPresenter.
	descriptor := currentDescriptor.
	currentDescriptor ifNil: [
		descriptorPanel := nil.
		^ self rebuildLayout ].
	descriptorPanel := SpNotebookPresenter new.
	descriptorPanel
		addPage: (SpNotebookPage title: 'Properties' provider: [
					 | inner |
					 inner := currentDescriptor buildPanelFor: currentPresenter.
					 SpPresenter new
						 layout: (SpScrollableLayout new
								  child: inner layout;
								  yourself);
						 yourself ]);
		addPage: (SpNotebookPage title: 'Style' provider: [
					 (DdPropertyDescriptor isStyleable: currentPresenter)
						 ifTrue: [ currentDescriptor buildStylePanelFor: currentPresenter ]
						 ifFalse: [ self notStyleablePage ] ]);
		addPage: (SpNotebookPage title: 'Layout' provider: [ self layoutPage ]).
	self rebuildLayout

]

{ #category : 'private' }
DdPropertyPanelPresenter >> rebuildLayout [

	self
		layout: self defaultLayout;
		needRebuild: true;
		updatePresenter
]

{ #category : 'layout' }
DdPropertyPanelPresenter >> refreshCodeEditor [
	"The code editor shows the method that was just recompiled: reload it and highlight the selected widget again."

	| designer editor |
	canvas ifNil: [ ^ self ].
	designer := canvas designer.
	designer ifNil: [ ^ self ].
	editor := designer codeEditor.
	editor ifNil: [ ^ self ].
	editor refreshCode.
	(editor respondsTo: #rehighlightSelection) ifTrue: [ editor rehighlightSelection ]

]

{ #category : 'updating' }
DdPropertyPanelPresenter >> syncTarget: aPresenter subPresenter: aSubPresenter [
    targetPresenter := aPresenter.
    subPresenter := aSubPresenter.
    varNameInput text: (self varNameForSubPresenter ifNil: [ '' ])
]

{ #category : 'layout' }
DdPropertyPanelPresenter >> target: aPresenter subPresenter: aSubPresenter onClass: aClass canvas: aCanvas [
"Sets the target, sub-presenter, class and canvas, pre-populates the variable name input, and rebuilds the descriptor panel."
 
    targetPresenter := aPresenter.
    subPresenter := aSubPresenter.
    editedClass := aClass.
    canvas := aCanvas.
    varNameInput text: (self varNameForSubPresenter ifNil: [ '' ]).
    self rebuildDescriptorPanel
]

{ #category : 'renaming' }
DdPropertyPanelPresenter >> validateNewVarName: aString [
	"nil when aString can be the new name of the selected widget's variable, else why not."

	| own |
	(aString notEmpty and: [
		 aString first isLetter and: [
			 aString first isLowercase and: [
				 aString allSatisfy: [ :each | each isAlphaNumeric or: [ each = $_ ] ] ] ] ])
		ifFalse: [ ^ '''' , aString , ''' is not a valid variable name' ].
	(#( 'self' 'super' 'thisContext' 'nil' 'true' 'false' ) includes: aString) ifTrue: [
		^ '''' , aString , ''' is a reserved word' ].
	((editedClass allInstVarNames collect: [ :each | each asString ]) includes: aString) ifTrue: [
		^ 'The class already has a variable named ' , aString ].
	own := editedClass instVarNames collect: [ :each | each asString ].
	(own includes: self varNameForSubPresenter asString) ifFalse: [
		^ 'Only variables defined in ' , editedClass name , ' can be renamed here' ].
	^ nil

]

{ #category : 'accessing' }
DdPropertyPanelPresenter >> varNameForSubPresenter [
"Walks targetPresenter's inst vars to find the index at which subPresenter is stored, returning the corresponding variable name
or nil if not found."

    | searchIn |
    targetPresenter ifNil: [ ^ nil ].
    searchIn := (targetPresenter == subPresenter)
        ifTrue: [ targetPresenter owner ]
        ifFalse: [ targetPresenter ].
    
    searchIn ifNil: [ ^ nil ].
    
    1 to: searchIn class instSize do: [ :i |
        | val |
        val := searchIn instVarAt: i.
        val == subPresenter ifTrue: [ ^ searchIn class allInstVarNames at: i ].
        (val respondsTo: #mainPresenter) ifTrue: [
            val mainPresenter == subPresenter ifTrue: [ 
                ^ searchIn class allInstVarNames at: i ] ] ].
    
    ^ nil
]
