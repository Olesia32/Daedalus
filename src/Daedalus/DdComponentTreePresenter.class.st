"
I am the component tree of the designer. I show the layout model of the edited class as a tree and let the user select,
move, delete and wrap nodes and add containers. Each action goes through `DdLayoutEditor` and recompiles `defaultLayout`;
the designer is told about the change and about the selection through blocks.

### Hierarchy
`SpPresenter`
`DdComponentTreePresenter` (this is me)

### Instance Variables
- _treePresenter_: `SpTreePresenter` — the tree of layout nodes
- _presenterClass_: `Class` — the class being designed
- _rootNode_: `DdLayoutNode` — the root of the current model
- _refreshButton_, _upButton_, _downButton_, _deleteButton_, _wrapButton_, _addContainerButton_: `SpButtonPresenter` — the tree actions
- _kindList_: `SpDropListPresenter` — the container kind to add or wrap with
- _notifier_: `BlockClosure` — receives messages meant for the user
- _changeAction_: `BlockClosure` — called after the class was recompiled
- _selectionAction_: `BlockClosure` — called with the selected node

### Public API
- `DdComponentTreePresenter class>>#onClass:` — a tree for a presenter class
- `DdComponentTreePresenter>>#selectNodeAtPath:` — selects a node from the canvas
- `DdComponentTreePresenter>>#moveNodeAt:into:at:` and its grid and absolute variants — moves done by dragging
"
Class {
	#name : 'DdComponentTreePresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'treePresenter',
		'refreshButton',
		'presenterClass',
		'upButton',
		'downButton',
		'deleteButton',
		'notifier',
		'changeAction',
		'selectionAction',
		'rootNode',
		'kindList',
		'addContainerButton',
		'wrapButton'
	],
	#category : 'Daedalus-Daedalus-UI',
	#package : 'Daedalus',
	#tag : 'Daedalus-UI'
}

{ #category : 'instance creation' }
DdComponentTreePresenter class >> onClass: aClass [
	^ self new
		  presenterClass: aClass;
		  yourself
]

{ #category : 'actions' }
DdComponentTreePresenter >> addContainerToSelection [
	"Adds an empty container of the chosen kind inside the selected container, or after the selected widget."

	| kind |
	kind := self selectedContainerKind.
	kind ifNil: [ ^ self ].
	self
		editNode: (treePresenter selectedItem ifNil: [ rootNode ])
		with: [ :editor :path | editor addContainer: kind near: path ]
]

{ #category : 'layout' }
DdComponentTreePresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: treePresenter;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 4;
				   add: upButton;
				   add: downButton;
				   add: deleteButton;
				   add: refreshButton;
				   yourself)
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 4;
				   add: kindList;
				   add: addContainerButton width: 50;
				   add: wrapButton width: 50;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'accessing' }
DdComponentTreePresenter >> deleteButton [
	^ deleteButton
]

{ #category : 'actions' }
DdComponentTreePresenter >> deleteSelection [
	"Removes the selected node from defaultLayout, then every widget that was in it and is no longer
	in the layout: its lines in initializePresenters and its instance variable."

	| node names action |
	node := treePresenter selectedItem.
	node ifNil: [ ^ self ].
	names := self widgetNamesUnder: node.
	action := changeAction.
	changeAction := [
		self removeUnusedWidgets: names.
		action ifNotNil: [ action value ] ].
	[
		self editNode: node with: [ :editor :path |
			editor removeAt: path.
			path allButLast ] ]
		ensure: [ changeAction := action ]

]

{ #category : 'accessing' }
DdComponentTreePresenter >> downButton [
	^ downButton
]

{ #category : 'private' }
DdComponentTreePresenter >> editNode: aNode with: aBlock [

	| path editor current newPath |
	aNode ifNil: [ ^ self ].
	path := aNode path.
	[
		editor := DdLayoutEditor forClass: presenterClass.
		current := [ editor nodeAt: path ]
			           on: Error
			           do: [ nil ].
		(current notNil and: [ current treeLabel = aNode treeLabel ])
			ifFalse: [ ^ self error: 'The tree is out of date - press Refresh' ].
		newPath := aBlock value: editor value: path.
		editor applyTo: presenterClass ]
		on: Error
		do: [ :error | ^ self notifyUser: error messageText ].
	self showModelFrom: editor.
	newPath ifNotNil: [ self selectNodeAtPath: newPath ].
	changeAction ifNotNil: [ :action | action value ]
]

{ #category : 'private' }
DdComponentTreePresenter >> editSelection: aBlock [
	self editNode: treePresenter selectedItem with: aBlock
]

{ #category : 'initialization' }
DdComponentTreePresenter >> initializePresenters [

	super initializePresenters.
	treePresenter := self newTree.
	treePresenter
		children: [ :node | node children ];
		display: [ :node | node displayLabel ].
	upButton := self newButton.
	upButton
		label: 'Up';
		action: [ self moveSelectionUp ].
	downButton := self newButton.
	downButton
		label: 'Down';
		action: [ self moveSelectionDown ].
	deleteButton := self newButton.
	deleteButton
		label: 'Delete';
		action: [ self deleteSelection ].
	refreshButton := self newButton.
	refreshButton
		label: 'Refresh';
		action: [ self refresh ].
	kindList := self newDropList.
	kindList
		items: DdLayoutEditor containerKinds;
		display: [ :each | each value ].
	kindList selectIndex: 1.
	addContainerButton := self newButton.
	addContainerButton
		label: 'Add';
		action: [ self addContainerToSelection ].
	wrapButton := self newButton.
	wrapButton
		label: 'Wrap';
		action: [ self wrapSelection ].
	treePresenter whenSelectionChangedDo: [ :selection |
		self selectionChanged ].
	self updateButtons
]

{ #category : 'initialization' }
DdComponentTreePresenter >> initializeWindow: aWindowPresenter [
	aWindowPresenter
		title: 'Component tree';
		initialExtent: 320 @ 420
]

{ #category : 'private' }
DdComponentTreePresenter >> method: aCompiledMethod refersTo: aName [

	^ [ aCompiledMethod ast allChildren anySatisfy: [ :each | each isVariable and: [ each name = aName ] ] ]
		  on: Error
		  do: [ true ]

]

{ #category : 'actions' }
DdComponentTreePresenter >> moveNodeAt: aSourcePath into: aContainerPath at: anIndex [
"Moves the node at aSourcePath into the container at aContainerPath (position anIndex among its
children once the node has been taken out) and selects it at its new place."

	| node |
	node := rootNode ifNotNil: [ :root |
			        [ root nodeAtPath: aSourcePath ]
				        on: Error
				        do: [ nil ] ].
	node ifNil: [
		^ self notifyUser: 'The tree is out of date - press Refresh' ].
	self editNode: node with: [ :editor :path |
			editor moveAt: path toBoxAt: aContainerPath index: anIndex.
			DdLayoutEditor movedPathFor: path into: aContainerPath at: anIndex ]
]

{ #category : 'actions' }
DdComponentTreePresenter >> moveNodeAt: aSourcePath intoAbsolute: anAbsolutePath at: aPoint [
"Moves the node at aSourcePath to point aPoint inside the absolute layout at anAbsolutePath, and
selects it there."

	| node |
	node := rootNode ifNotNil: [ :root |
			        [ root nodeAtPath: aSourcePath ]
				        on: Error
				        do: [ nil ] ].
	node ifNil: [
		^ self notifyUser: 'The tree is out of date - press Refresh' ].
	self editNode: node with: [ :editor :path |
			| adjusted |
			editor moveAt: path toAbsoluteAt: anAbsolutePath point: aPoint.
			adjusted := DdLayoutEditor
				            shiftedTargetPath: anAbsolutePath
				            afterRemoving: path.
			adjusted , { (editor nodeAt: adjusted) children size } ]
]

{ #category : 'actions' }
DdComponentTreePresenter >> moveNodeAt: aSourcePath intoGrid: aGridPath cell: aCell [
"Moves the node at aSourcePath into cell aCell of the grid at aGridPath and selects it there."

	| node |
	node := rootNode ifNotNil: [ :root |
			        [ root nodeAtPath: aSourcePath ]
				        on: Error
				        do: [ nil ] ].
	node ifNil: [
		^ self notifyUser: 'The tree is out of date - press Refresh' ].
	self editNode: node with: [ :editor :path |
			| adjusted |
			editor moveAt: path toGridAt: aGridPath cell: aCell.
			adjusted := DdLayoutEditor
				            shiftedTargetPath: aGridPath
				            afterRemoving: path.
			adjusted , { (editor nodeAt: adjusted) children size } ]
]

{ #category : 'actions' }
DdComponentTreePresenter >> moveSelectionDown [
	self editSelection: [ :editor :path |
			editor moveDownAt: path.
			path allButLast , { (path last + 1) } ]
]

{ #category : 'actions' }
DdComponentTreePresenter >> moveSelectionUp [
	self editSelection: [ :editor :path |
			editor moveUpAt: path.
			path allButLast , { (path last - 1) } ]
]

{ #category : 'accessing' }
DdComponentTreePresenter >> notifier: aOneArgBlock [
	"Receives the text of messages meant for the user. Default: a dialog."

	notifier := aOneArgBlock
]

{ #category : 'private' }
DdComponentTreePresenter >> notifyUser: aString [
	notifier ifNil: [ ^ self inform: aString ].
	notifier value: aString
]

{ #category : 'accessing' }
DdComponentTreePresenter >> presenterClass: aClass [
	presenterClass := aClass.
	self refresh
]

{ #category : 'actions' }
DdComponentTreePresenter >> refresh [
"Re-reads defaultLayout of the edited class and rebuilds the tree."

	presenterClass ifNil: [ ^ self ].
	self showModelFrom: (DdLayoutEditor forClass: presenterClass)
]

{ #category : 'private' }
DdComponentTreePresenter >> removeUnusedWidgets: aCollection [
	"For every name of aCollection that defaultLayout no longer mentions: its statements leave
	initializePresenters (the assignment and the messages sent to it) and the instance variable goes.
	A widget still used by another method (connectPresenters ...) is only taken out of the layout:
	its variable and its lines stay, so that method keeps working."

	| layout unused source ast kept |
	layout := presenterClass compiledMethodAt: #defaultLayout ifAbsent: [ nil ].
	unused := (aCollection asSet reject: [ :each |
		           layout notNil and: [ self method: layout refersTo: each ] ]) select: [ :each |
		          presenterClass instVarNames includes: each ].
	kept := unused select: [ :name |
		        presenterClass withAllSubclasses anySatisfy: [ :class |
			        class methods anySatisfy: [ :method |
				        method selector ~= #initializePresenters and: [ self method: method refersTo: name ] ] ] ].
	unused := unused reject: [ :name | kept includes: name ].
	unused ifNotEmpty: [
		source := presenterClass sourceCodeAt: #initializePresenters ifAbsent: [ nil ].
		source ifNotNil: [
			ast := OCParser parseMethod: source.
			(ast body statements select: [ :stmt |
				 unused anySatisfy: [ :name |
					 (DdPresenterProperties new varName: name; yourself) belongsToVar: stmt ] ]) do: [ :stmt |
				ast body removeNode: stmt ].
			presenterClass compile: ast formattedCode classified: 'initialization' ].
		unused do: [ :name |
			(presenterClass withAllSubclasses anySatisfy: [ :class |
				 class methods anySatisfy: [ :method | self method: method refersTo: name ] ])
				ifFalse: [ presenterClass removeInstVarNamed: name ] ] ].
	kept ifNotEmpty: [
		self notifyUser: (', ' join: kept asSortedCollection)
			, ' is used in other methods - removed from the layout only, its variable and code are kept' ]

]

{ #category : 'accessing' }
DdComponentTreePresenter >> rootNode [

	^ rootNode
]

{ #category : 'actions' }
DdComponentTreePresenter >> selectContainerKind: aKey [
	kindList selectItem:
		(DdLayoutEditor containerKinds detect: [ :each | each key = aKey ])
]

{ #category : 'actions' }
DdComponentTreePresenter >> selectNodeAtPath: aPath [
	"aPath is relative to the root node; the tree's own path starts with the index among roots."

	treePresenter selectPath: #( 1 ) , aPath
]

{ #category : 'actions' }
DdComponentTreePresenter >> selectedContainerKind [
	^ kindList selectedItem ifNotNil: [ :each | each key ]
]

{ #category : 'accessing' }
DdComponentTreePresenter >> selectedNode [
	^ treePresenter selectedItem
]

{ #category : 'private' }
DdComponentTreePresenter >> selectionChanged [
	self updateButtons.
	selectionAction ifNotNil: [ :action |
		action value: treePresenter selectedItem ]
]

{ #category : 'actions' }
DdComponentTreePresenter >> showModelFrom: anEditor [

	rootNode := anEditor root.
	treePresenter roots:
		(rootNode ifNil: [ #(  ) ] ifNotNil: [ :r | { r } ]).
	treePresenter expandAll.
	self updateButtons
]

{ #category : 'actions' }
DdComponentTreePresenter >> swapNodesAt: aSourcePath with: aSwapPath [
"Exchanges the grid cells of the two widgets and keeps the dragged one selected."

	| node |
	node := rootNode ifNotNil: [ :root |
			        [ root nodeAtPath: aSourcePath ]
				        on: Error
				        do: [ nil ] ].
	node ifNil: [
		^ self notifyUser: 'The tree is out of date - press Refresh' ].
	self editNode: node with: [ :editor :path |
			editor swapGridCells: path with: aSwapPath.
			path ]
]

{ #category : 'accessing' }
DdComponentTreePresenter >> treePresenter [
	^ treePresenter
]

{ #category : 'accessing' }
DdComponentTreePresenter >> upButton [
	^ upButton
]

{ #category : 'private' }
DdComponentTreePresenter >> updateButtons [
	| node |
	node := treePresenter selectedItem.
	upButton enabled: (node notNil and: [ node canMoveUp ]).
	downButton enabled: (node notNil and: [ node canMoveDown ]).
	deleteButton enabled: (node notNil and: [ node canDelete ]).
	addContainerButton enabled: rootNode notNil.
	wrapButton enabled: (node notNil and: [ node canDelete ])
]

{ #category : 'accessing' }
DdComponentTreePresenter >> whenLayoutChangedDo: aBlock [
	"Called after the edited class has been recompiled by an action of this tree."

	changeAction := aBlock
]

{ #category : 'accessing' }
DdComponentTreePresenter >> whenNodeSelectedDo: aOneArgBlock [	
	"Called with the selected node, or nil when the selection is cleared."

	selectionAction := aOneArgBlock
]

{ #category : 'private' }
DdComponentTreePresenter >> widgetNamesUnder: aNode [

	(aNode isKindOf: DdWidgetNode) ifTrue: [ ^ { aNode varName asString } ].
	(aNode respondsTo: #children) ifFalse: [ ^ #(  ) ].
	^ aNode children flatCollect: [ :each | self widgetNamesUnder: each ]

]

{ #category : 'accessing' }
DdComponentTreePresenter >> wrapButton [
	^ wrapButton
]

{ #category : 'actions' }
DdComponentTreePresenter >> wrapSelection [
"Wraps the selected node in a new container of the chosen kind."

	| kind |
	kind := self selectedContainerKind.
	kind ifNil: [ ^ self ].
	self editSelection: [ :editor :path | editor wrapAt: path in: kind ]
]
