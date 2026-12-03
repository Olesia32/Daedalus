"
I am the start window of Daedalus (Browse > Daedalus), a short dialog in one window: a welcome page with a picture, a few words about the designer and the choice between a new and an existing form; then either the name and package of the new form (an SpPresenter subclass is made) or a searchable list of every SpPresenter subclass of the image. At the end the designer is opened on the class.
"
Class {
	#name : 'DdLauncherPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'page',
		'picture',
		'descriptionLabel',
		'newFormButton',
		'existingFormButton',
		'closeButton',
		'nameInput',
		'packageInput',
		'hintLabel',
		'createButton',
		'searchInput',
		'classList',
		'allClasses',
		'openButton',
		'backButton'
	],
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'accessing' }
DdLauncherPresenter class >> defaultPackageName [

	^ 'DaedalusForms'

]

{ #category : 'pictures' }
DdLauncherPresenter class >> labyrinthOfSize: aSize rings: aCount wall: aWidth [
	"A labyrinth in the shape of the letter D - Daedalus built the one of Knossos: aCount nested D-shaped
	walls, each with a gap on the other side than the one before, and a golden centre."

	| form canvas step wallColor |
	form := Form extent: aSize @ aSize depth: 32.
	form fillColor: Color transparent.
	canvas := form getCanvas.
	wallColor := Color r: 0.16 g: 0.29 b: 0.52.
	step := aSize // (2 * aCount + 1).
	0 to: aCount - 1 do: [ :ring |
		| inset rect half |
		inset := ring * step.
		rect := inset @ inset corner: (aSize - inset) @ (aSize - inset).
		half := rect height // 2.
		"the round right side, then the straight left part"
		canvas
			frameOval: ((rect right - (2 * half)) @ rect top extent: (2 * half) @ rect height)
			width: aWidth
			color: wallColor.
		form fill: ((rect left + aWidth) @ (rect top + aWidth) corner: (rect right - half) @ (rect bottom - aWidth)) fillColor: Color transparent.
		canvas fillRectangle: (rect left @ rect top extent: (rect width - half) @ aWidth) color: wallColor.
		canvas fillRectangle: (rect left @ (rect bottom - aWidth) extent: (rect width - half) @ aWidth) color: wallColor.
		canvas fillRectangle: (rect left @ rect top extent: aWidth @ rect height) color: wallColor.
		"the gap: on the left, then on the right, in turn"
		ring even
			ifTrue: [ form fill: (rect left @ ((aSize // 2) - (step // 2)) extent: aWidth @ step) fillColor: Color transparent ]
			ifFalse: [ form fill: ((rect right - aWidth) @ ((aSize // 2) - (step // 2)) extent: aWidth @ step) fillColor: Color transparent ] ].
	canvas
		fillRectangle: (((aSize // 2) - (step // 2)) @ ((aSize // 2) - (step // 2)) extent: step @ step)
		color: (Color r: 0.93 g: 0.68 b: 0.13).
	^ form

]

{ #category : 'world menu' }
DdLauncherPresenter class >> menuCommandOn: aBuilder [
	<worldMenu>

	(aBuilder item: #Daedalus)
		parent: #Browsing;
		order: 3;
		label: 'Daedalus';
		help: 'Visual designer of Spec presenters: create a new form or edit an existing one.';
		icon: self menuIcon;
		action: [ self openLauncher ]

]

{ #category : 'pictures' }
DdLauncherPresenter class >> menuIcon [

	^ self labyrinthOfSize: 16 rings: 2 wall: 2

]

{ #category : 'opening' }
DdLauncherPresenter class >> openLauncher [
	"Opens the start window; initialExtent: is not honoured here, the window is sized once it is open."

	| launcher |
	launcher := self new.
	launcher open.
	launcher withWindowDo: [ :window | window window ifNotNil: [ :morph | morph extent: 520 @ 430 ] ].
	^ launcher

]

{ #category : 'pictures' }
DdLauncherPresenter class >> welcomePicture [

	^ self labyrinthOfSize: 132 rings: 4 wall: 4

]

{ #category : 'accessing' }
DdLauncherPresenter >> backButton [
	^ backButton

]

{ #category : 'layout' }
DdLauncherPresenter >> buttonsLayoutWith: aCollection [

	| row |
	row := SpBoxLayout newLeftToRight spacing: 6.
	aCollection do: [ :each | row addLast: each withConstraints: [ :constraints | constraints width: 130 ] ].
	^ row

]

{ #category : 'accessing' }
DdLauncherPresenter >> classList [
	^ classList

]

{ #category : 'initialization' }
DdLauncherPresenter >> connectPresenters [

	nameInput whenTextChangedDo: [ self updateNewPage ].
	packageInput whenTextChangedDo: [ self updateNewPage ].
	nameInput whenSubmitDo: [ :text | self createAndOpen ].
	searchInput whenTextChangedDo: [ :text | self filterBy: text asString ].
	classList whenSelectionChangedDo: [ openButton enabled: classList selectedItem notNil ].
	classList whenActivatedDo: [ :selection | self openSelected ]

]

{ #category : 'actions' }
DdLauncherPresenter >> createAndOpen [

	| name package |
	name := nameInput text asString trimBoth.
	package := packageInput text asString trimBoth.
	(self problemWithNewName: name package: package) ifNotNil: [ ^ self updateNewPage ].
	self openDesignerOn: (self createClassNamed: name inPackage: package)

]

{ #category : 'accessing' }
DdLauncherPresenter >> createButton [
	^ createButton

]

{ #category : 'actions' }
DdLauncherPresenter >> createClassNamed: aName inPackage: aPackageName [
	"A new form: an SpPresenter subclass with an empty initializePresenters and an empty vertical box."

	| class |
	class := (SpPresenter << aName asSymbol)
		         package: aPackageName;
		         install.
	class
		compile: 'initializePresenters' , String cr , String cr , String tab , 'super initializePresenters'
		classified: 'initialization'.
	class
		compile: 'defaultLayout' , String cr , String cr , String tab , '^ SpBoxLayout newTopToBottom'
		classified: 'layout'.
	^ class

]

{ #category : 'layout' }
DdLauncherPresenter >> defaultLayout [

	^ self welcomeLayout

]

{ #category : 'accessing' }
DdLauncherPresenter >> existingFormButton [
	^ existingFormButton

]

{ #category : 'layout' }
DdLauncherPresenter >> existingFormLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 10;
				   add: (self newImage image: self class menuIcon) width: 20;
				   add: (self newLabel
						    label: 'Edit an existing form: choose a presenter class (double-click opens it).';
						    yourself);
				   yourself)
		  expand: false;
		  add: searchInput expand: false;
		  add: classList;
		  add: (self buttonsLayoutWith: { backButton. openButton }) expand: false;
		  yourself

]

{ #category : 'actions' }
DdLauncherPresenter >> filterBy: aString [

	| text |
	text := aString trimBoth.
	classList items: (text isEmpty
			 ifTrue: [ allClasses asArray ]
			 ifFalse: [
				 (allClasses select: [ :each |
					  (each name includesSubstring: text caseSensitive: false) or: [
						  each package name includesSubstring: text caseSensitive: false ] ]) asArray ]).
	classList items size = 1 ifTrue: [ classList selectIndex: 1 ].
	openButton enabled: classList selectedItem notNil

]

{ #category : 'layout' }
DdLauncherPresenter >> headerLayoutWith: aText [
	"The picture at the left and aText at the right - the top of every page."

	^ SpBoxLayout newLeftToRight
		  spacing: 12;
		  add: picture width: 140;
		  add: (SpBoxLayout newTopToBottom
				   spacing: 6;
				   add: aText;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
DdLauncherPresenter >> hintLabel [
	^ hintLabel

]

{ #category : 'initialization' }
DdLauncherPresenter >> initializePresenters [

	super initializePresenters.
	picture := self newImage image: self class welcomePicture.
	descriptionLabel := self newText.
	descriptionLabel
		beNotEditable;
		text: 'A visual designer for Spec 2 forms'.
	newFormButton := self newButton
		                 label: 'Create a new form';
		                 icon: (self iconNamed: #add);
		                 help: 'A new SpPresenter subclass';
		                 action: [ self showPage: #new ];
		                 yourself.
	existingFormButton := self newButton
		                      label: 'Edit an existing form';
		                      icon: (self iconNamed: #edit);
		                      help: 'Any SpPresenter subclass of the image';
		                      action: [ self showPage: #existing ];
		                      yourself.
	closeButton := self newButton
		               label: 'Close';
		               action: [
			               self withWindowDo: [ :window | window close ] ];
		               yourself.
	backButton := self newButton
		              label: 'Back';
		              icon: (self iconNamed: #back);
		              action: [ self showPage: #welcome ];
		              yourself.
	nameInput := self newTextInput placeholder:
		             'e.g. CustomerFormPresenter'.
	packageInput := self newTextInput text: self class defaultPackageName.
	hintLabel := self newLabel.
	createButton := self newButton
		                label: 'Create and open';
		                action: [ self createAndOpen ];
		                yourself.
	searchInput := self newTextInput placeholder:
		               'Type a part of the class or package name'.
	allClasses := (SpPresenter allSubclasses reject: [ :each |
		               each isMeta or: [ each isObsolete ] ])
		              asSortedCollection: [ :a :b | a name <= b name ].
	classList := self newList.
	classList
		display: [ :each | each name , '   (' , each package name , ')' ];
		items: allClasses asArray.
	openButton := self newButton
		              label: 'Open';
		              action: [ self openSelected ];
		              yourself.
	page := #welcome
]

{ #category : 'initialization' }
DdLauncherPresenter >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Daedalus';
		initialExtent: 520 @ 430

]

{ #category : 'accessing' }
DdLauncherPresenter >> nameInput [
	^ nameInput

]

{ #category : 'accessing' }
DdLauncherPresenter >> newFormButton [
	^ newFormButton

]

{ #category : 'layout' }
DdLauncherPresenter >> newFormLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 8;
		  add: (self headerLayoutWith: (self newText
						    beNotEditable;
						    text:
							    'New form. Daedalus makes a subclass of SpPresenter opens it in the designer. Give the class a name (it starts with a capital letter) and choose the package it goes to.';
						    yourself))
		  height: 150;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 6;
				   add: 'Class name' width: 80;
				   add: nameInput;
				   yourself)
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 6;
				   add: 'Package' width: 80;
				   add: packageInput;
				   yourself)
		  expand: false;
		  add: hintLabel expand: false;
		  add: SpBoxLayout newTopToBottom;
		  add: (self buttonsLayoutWith: {
					   backButton.
					   createButton })
		  expand: false;
		  yourself
]

{ #category : 'accessing' }
DdLauncherPresenter >> openButton [
	^ openButton

]

{ #category : 'actions' }
DdLauncherPresenter >> openDesignerOn: aClass [

	self withWindowDo: [ :window | window close ].
	DaedalusApplication runOn: aClass

]

{ #category : 'actions' }
DdLauncherPresenter >> openSelected [

	classList selectedItem ifNotNil: [ :class | self openDesignerOn: class ]

]

{ #category : 'accessing' }
DdLauncherPresenter >> packageInput [
	^ packageInput

]

{ #category : 'accessing' }
DdLauncherPresenter >> page [
	^ page

]

{ #category : 'actions' }
DdLauncherPresenter >> problemWithNewName: aName package: aPackageName [
	"nil, or why no class can be made with that name."

	aName isEmpty ifTrue: [ ^ 'Type the name of the new class' ].
	(aName first isUppercase and: [ aName allSatisfy: [ :each | each isLetter or: [ each isDigit or: [ each = $_ ] ] ] ])
		ifFalse: [ ^ 'The name starts with a capital letter and has only letters and digits' ].
	(Smalltalk globals includesKey: aName asSymbol) ifTrue: [ ^ aName , ' already exists - use Edit an existing form' ].
	aPackageName isEmpty ifTrue: [ ^ 'Type the package of the new class' ].
	^ nil

]

{ #category : 'accessing' }
DdLauncherPresenter >> searchInput [
	^ searchInput

]

{ #category : 'actions' }
DdLauncherPresenter >> showPage: aSymbol [

	page := aSymbol.
	aSymbol = #welcome ifTrue: [ self layout: self welcomeLayout ].
	aSymbol = #new ifTrue: [
		self layout: self newFormLayout.
		self updateNewPage.
		nameInput takeKeyboardFocus ].
	aSymbol = #existing ifTrue: [
		self layout: self existingFormLayout.
		openButton enabled: classList selectedItem notNil.
		searchInput takeKeyboardFocus ]

]

{ #category : 'actions' }
DdLauncherPresenter >> updateNewPage [
	"The hint under the fields says what is missing; Create works only when nothing is."

	| problem |
	problem := self
		           problemWithNewName: nameInput text asString trimBoth
		           package: packageInput text asString trimBoth.
	hintLabel label: (problem ifNil: [ 'SpPresenter subclass: #' , nameInput text asString trimBoth , ' - package ' , packageInput text asString trimBoth ]).
	createButton enabled: problem isNil

]

{ #category : 'layout' }
DdLauncherPresenter >> welcomeLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 10;
		  spacing: 10;
		  add: (self headerLayoutWith: descriptionLabel) height: 150;
		  add: (self newLabel label: 'What would you like to do?') expand: false;
		  add: newFormButton height: 40;
		  add: existingFormButton height: 40;
		  add: SpBoxLayout newTopToBottom;
		  add: (self buttonsLayoutWith: { closeButton }) expand: false;
		  yourself

]
