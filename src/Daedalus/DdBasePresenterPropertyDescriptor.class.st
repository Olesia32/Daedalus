"
I am the base class for all widget property descriptors. I own and build the common style fields (font, colors, borders, size) that
apply to every widget type. Subclasses extend me with widget-specific fields by overriding `addSpecificFieldsTo:for:`.

### Hierarchy
`Object`
`DdPropertyDescriptor`
`DdBasePresenterPropertyDescriptor` (this is me)

### Instance Variables
- _fontSizeInput_: `SpTextInputFieldPresenter`
- _colorInput_: `SpTextInputFieldPresenter`
- _backgroundColorInput_: `SpTextInputFieldPresenter`
- _borderColorInput_: `SpTextInputFieldPresenter`
- _borderWidthInput_: `SpTextInputFieldPresenter`
- _boldCheckbox_: `SpCheckBoxPresenter`
- _italicCheckbox_: `SpCheckBoxPresenter`
- _widthInput_: `SpTextInputFieldPresenter`
- _heightInput_: `SpTextInputFieldPresenter`
"
Class {
	#name : 'DdBasePresenterPropertyDescriptor',
	#superclass : 'DdPropertyDescriptor',
	#instVars : [
		'fontSizeInput',
		'colorInput',
		'backgroundColorInput',
		'borderColorInput',
		'borderWidthInput',
		'boldCheckbox',
		'italicCheckbox',
		'widthInput',
		'heightInput',
		'styleable'
	],
	#category : 'Daedalus-Daedalus-DataModel',
	#package : 'Daedalus',
	#tag : 'Daedalus-DataModel'
}

{ #category : 'adding' }
DdBasePresenterPropertyDescriptor >> addSpecificFieldsTo: arg1 for: arg2 [

	
]

{ #category : 'building' }
DdBasePresenterPropertyDescriptor >> buildPanelFor: aPresenter [
"Builds and returns a presenter containing only the widget-specific fields by calling addSpecificFieldsTo:for: on a fresh layout."
	| specificLayout |
	self initializeFieldsFor: aPresenter.
	specificLayout := SpBoxLayout newTopToBottom spacing: 4.
	self addSpecificFieldsTo: specificLayout for: aPresenter.

	^ SpPresenter new
		  layout: specificLayout;
		  yourself
]

{ #category : 'building' }
DdBasePresenterPropertyDescriptor >> buildStylePanelFor: aPresenter [
	"Font size, colours, border, bold, italic. The size is set in the Layout tab."

	| styleLayout |
	fontSizeInput ifNil: [ self initializeFieldsFor: aPresenter ].
	styleLayout := SpBoxLayout newTopToBottom spacing: 4.
	styleLayout
		add: (self rowFor: 'Font size' input: fontSizeInput) expand: false;
		add: (self rowFor: 'Color' input: colorInput) expand: false;
		add: (self rowFor: 'Background' input: backgroundColorInput) expand: false;
		add: (self rowFor: 'Border color' input: borderColorInput) expand: false;
		add: (self rowFor: 'Border width' input: borderWidthInput) expand: false;
		add: boldCheckbox expand: false;
		add: italicCheckbox expand: false;
		add: (SpLabelPresenter new label: 'Width, height: Layout tab'; yourself) expand: false.
	^ SpPresenter new
		  layout: styleLayout;
		  yourself

]

{ #category : 'colors' }
DdBasePresenterPropertyDescriptor >> chooseColorFor: anInput [
	"Opens the colour picker on the colour of anInput. Ok writes it into the field as #RRGGBB.
	Answers the dialog."

	| picker dialog |
	picker := SpColorPicker new.
	picker whenColorChangedDo: [ :color | ].
	picker setColor: ((self colorFrom: anInput text) ifNil: [ Color white ]).
	dialog := picker asDialogWindow.
	dialog
		title: 'Choose a colour';
		okAction: [
			picker color ifNotNil: [ :color | anInput text: '#' , color asHexString ] ].
	dialog open.
	"initialExtent: is not honoured by this dialog: the window is sized once it is open"
	dialog window ifNotNil: [ :window | window extent: 320 @ 440 ].
	^ dialog

]

{ #category : 'collecting' }
DdBasePresenterPropertyDescriptor >> collectPropertiesWithVarName: varName [
	"One property per filled style field; a field that was loaded with a value and is now empty
	removes its line. Nothing at all for a widget that has no styles. Width and height belong to the
	Layout tab and are not collected here."

	| result keyword |
	result := OrderedCollection new.
	styleable == false ifTrue: [ ^ result ].
	keyword := [ :input :selector :converter |
		input text asString trim
			ifEmpty: [
				(input propertyAt: #ddLoaded ifAbsent: [ '' ]) ifNotEmpty: [
					result add: (DdRemoveProperties new
							 varName: varName;
							 selector: selector;
							 styleKey: (selector copyWithout: $:) asSymbol;
							 yourself) ] ]
			ifNotEmpty: [ :text |
				result add: (DdKeywordProperties new
						 varName: varName;
						 selector: selector;
						 value: (converter value: text);
						 yourself) ] ].
	keyword value: fontSizeInput value: 'fontSize:' value: [ :text | text asInteger ].
	keyword value: colorInput value: 'color:' value: [ :text | text ].
	keyword value: backgroundColorInput value: 'backgroundColor:' value: [ :text | text ].
	keyword value: borderColorInput value: 'borderColor:' value: [ :text | text ].
	keyword value: borderWidthInput value: 'borderWidth:' value: [ :text | text asInteger ].
	result add: (DdUnaryProperties new
			 varName: varName;
			 selector: 'bold';
			 oppositeSelector: 'notBold';
			 state: boldCheckbox state;
			 yourself).
	result add: (DdUnaryProperties new
			 varName: varName;
			 selector: 'italic';
			 oppositeSelector: 'notItalic';
			 state: italicCheckbox state;
			 yourself).
	^ result

]

{ #category : 'colors' }
DdBasePresenterPropertyDescriptor >> colorButtonFor: anInput [

	| button |
	button := SpButtonPresenter new.
	button
		help: 'Choose a colour';
		action: [ self chooseColorFor: anInput ].
	self updateSwatch: button from: anInput.
	anInput whenTextChangedDo: [ self updateSwatch: button from: anInput ].
	anInput propertyAt: #ddSwatch put: button.
	^ button

]

{ #category : 'colors' }
DdBasePresenterPropertyDescriptor >> colorFrom: aString [
	"The colour written as #RRGGBB (or RRGGBB) in aString, or nil."

	| hex |
	hex := (aString ifNil: [ '' ]) asString trimBoth copyWithout: $#.
	(hex size = 6 and: [ hex allSatisfy: [ :each | each isDigit or: [ 'abcdefABCDEF' includes: each ] ] ])
		ifFalse: [ ^ nil ].
	^ [ Color fromHexString: hex ] on: Error do: [ nil ]

]

{ #category : 'initialization' }
DdBasePresenterPropertyDescriptor >> initializeFieldsFor: aPresenter [
	"Creates the style fields and fills them from aPresenter's styleProperties. Each field remembers
	what it was loaded with (#ddLoaded), so that clearing it can remove the line from the code."

	| props setText |
	styleable := DdPropertyDescriptor isStyleable: aPresenter.
	fontSizeInput := SpTextInputFieldPresenter new.
	colorInput := SpTextInputFieldPresenter new.
	backgroundColorInput := SpTextInputFieldPresenter new.
	borderColorInput := SpTextInputFieldPresenter new.
	borderWidthInput := SpTextInputFieldPresenter new.
	boldCheckbox := SpCheckBoxPresenter new label: 'Bold'.
	italicCheckbox := SpCheckBoxPresenter new label: 'Italic'.
	widthInput := SpTextInputFieldPresenter new.
	heightInput := SpTextInputFieldPresenter new.
	props := styleable
		         ifTrue: [ [ aPresenter styleProperties ] on: Error do: [ Dictionary new ] ]
		         ifFalse: [ Dictionary new ].
	setText := [ :input :key |
		| value |
		value := props at: key ifAbsent: [ nil ].
		(value isString or: [ value isNumber ]) ifTrue: [ input text: value asString ].
		input propertyAt: #ddLoaded put: input text asString ].
	setText value: fontSizeInput value: #fontSize.
	setText value: colorInput value: #color.
	setText value: backgroundColorInput value: #backgroundColor.
	setText value: borderColorInput value: #borderColor.
	setText value: borderWidthInput value: #borderWidth.
	setText value: widthInput value: #width.
	setText value: heightInput value: #height.
	boldCheckbox state: (props at: #bold ifAbsent: [ false ]) == true.
	italicCheckbox state: (props at: #italic ifAbsent: [ false ]) == true

]

{ #category : 'colors' }
DdBasePresenterPropertyDescriptor >> isColorInput: anInput [

	^ anInput notNil and: [
		  anInput == colorInput or: [ anInput == backgroundColorInput or: [ anInput == borderColorInput ] ] ]

]

{ #category : 'private' }
DdBasePresenterPropertyDescriptor >> rowFor: aLabel input: anInput [
	"A label and an input; a colour field also gets its swatch button."

	| row |
	row := SpBoxLayout newLeftToRight.
	row
		spacing: 4;
		add: (SpLabelPresenter new label: aLabel) width: 80;
		add: anInput.
	(self isColorInput: anInput) ifTrue: [ row add: (self colorButtonFor: anInput) width: 26 ].
	^ row

]

{ #category : 'colors' }
DdBasePresenterPropertyDescriptor >> updateSwatch: aButton from: anInput [
	"The button shows the colour of the field; an empty or unreadable field shows an empty square."

	| color form |
	color := self colorFrom: anInput text.
	form := Form extent: 14 @ 14 depth: 32.
	form fillColor: (color ifNil: [ Color white ]).
	form border: form boundingBox width: 1 fillColor: Color gray.
	color ifNil: [
		form getCanvas line: 2 @ 11 to: 11 @ 2 width: 1 color: Color gray ].
	aButton icon: form

]
