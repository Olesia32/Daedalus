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
"Builds and returns a presenter with all common style fields (font size, colors, border, bold, italic, width, height)."

	| styleLayout |
	fontSizeInput ifNil: [ self initializeFieldsFor: aPresenter ].
	styleLayout := SpBoxLayout newTopToBottom spacing: 4.
	styleLayout
		add: (self rowFor: 'Font size' input: fontSizeInput) expand: false;
		add: (self rowFor: 'Color' input: colorInput) expand: false;
		add: (self rowFor: 'Background' input: backgroundColorInput)
		expand: false;
		add: (self rowFor: 'Border color' input: borderColorInput)
		expand: false;
		add: (self rowFor: 'Border width' input: borderWidthInput)
		expand: false;
		add: boldCheckbox expand: false;
		add: italicCheckbox expand: false;
		add: (self rowFor: 'Width' input: widthInput) expand: false;
		add: (self rowFor: 'Height' input: heightInput) expand: false.

	^ SpPresenter new
		  layout: styleLayout;
		  yourself
]

{ #category : 'collecting' }
DdBasePresenterPropertyDescriptor >> collectPropertiesWithVarName: varName [
	"One property per filled style field; a field that was loaded with a value and is now empty
	removes its line. Nothing at all for a widget that has no styles."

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
	keyword value: widthInput value: 'width:' value: [ :text | text asInteger ].
	keyword value: heightInput value: 'height:' value: [ :text | text asInteger ].
	^ result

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

{ #category : 'private' }
DdBasePresenterPropertyDescriptor >> rowFor: arg1 input: arg2 [
"Returns a left-to-right row layout with a fixed-width label and an input field, used to build uniform property rows."

	| tmp2 |
	tmp2 := SpBoxLayout newLeftToRight.
	tmp2
		spacing: 4;
		add: (SpLabelPresenter new label: arg1) width: 80;
		add: arg2.
	^ tmp2 yourself
]
