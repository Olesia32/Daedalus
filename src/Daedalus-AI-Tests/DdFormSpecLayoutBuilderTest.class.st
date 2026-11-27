Class {
	#name : 'DdFormSpecLayoutBuilderTest',
	#superclass : 'TestCase',
	#category : 'Daedalus-AI-Tests',
	#package : 'Daedalus-AI-Tests'
}

{ #category : 'helpers' }
DdFormSpecLayoutBuilderTest >> assertProblems: aCollection mention: aString [

	self assert: (aCollection anySatisfy: [ :each | each includesSubstring: aString ])

]

{ #category : 'fixtures' }
DdFormSpecLayoutBuilderTest >> contactsPanedJson [
	"Gemini, request 2: list on the left, details on the right. No direction on the paned."

	^ '{"version":2,"root":{"children":[
{"layout":"box","direction":"vertical","props":{"spacing":5},"name":"leftPanel","children":[
{"name":"contactsLabel","props":{"label":"Контакти"},"widget":"label"},
{"name":"contactList","props":{"items":["Контакт 1","Контакт 2","Контакт 3"]},"widget":"list","constraints":{"expand":true}}]},
{"layout":"box","direction":"vertical","props":{"spacing":5},"name":"rightPanel","children":[
{"name":"detailsLabel","props":{"label":"Деталі контакту"},"widget":"label"},
{"name":"nameLabel","props":{"label":"Ім''я:"},"widget":"label"},
{"name":"nameInput","props":{"placeholder":"Введіть ім''я"},"widget":"textInput"},
{"name":"phoneLabel","props":{"label":"Телефон:"},"widget":"label"},
{"name":"phoneInput","props":{"placeholder":"Введіть телефон"},"widget":"textInput"},
{"name":"emailLabel","props":{"label":"Email:"},"widget":"label"},
{"name":"emailInput","props":{"placeholder":"Введіть email"},"widget":"textInput"},
{"name":"notesLabel","props":{"label":"Нотатки:"},"widget":"label"},
{"name":"notesArea","props":{"text":""},"widget":"textArea","constraints":{"expand":true}},
{"layout":"box","direction":"horizontal","props":{"spacing":5},"name":"buttonBox","children":[
{"name":"saveButton","props":{"label":"Зберегти"},"widget":"button","constraints":{"expand":true}},
{"name":"deleteButton","props":{"label":"Видалити"},"widget":"button","constraints":{"expand":true}}]}]}],
"name":"contactViewerPaned","layout":"paned"}}'

]

{ #category : 'fixtures' }
DdFormSpecLayoutBuilderTest >> loginFormJson [
	"Gemini, request 3: explicit heights, expand: false written next to each of them."

	^ '{"version":2,"root":{"layout":"box","direction":"vertical","props":{"spacing":10},"name":"loginForm","children":[
{"name":"titleLabel","props":{"label":"Вхід в систему"},"widget":"label","constraints":{"expand":false,"height":30}},
{"name":"loginInput","props":{"placeholder":"Логін"},"widget":"textInput","constraints":{"expand":false,"height":25}},
{"name":"passwordInput","props":{"placeholder":"Пароль"},"widget":"textInput","constraints":{"expand":false,"height":25}},
{"name":"rememberCheckbox","props":{"checked":false,"label":"Запамʼятати мене"},"widget":"checkbox","constraints":{"expand":false}},
{"name":"loginButton","props":{"label":"Увійти"},"widget":"button","constraints":{"expand":false,"height":40}}]}}'

]

{ #category : 'helpers' }
DdFormSpecLayoutBuilderTest >> namesOf: aNode [

	^ (aNode widgetNames collect: [ :each | each asString ]) asArray

]

{ #category : 'helpers' }
DdFormSpecLayoutBuilderTest >> problemsFor: aJsonString [

	[ DdFormSpecLayoutBuilder sourceFor: (STONJSON fromString: aJsonString) ]
		on: DdFormSpecError
		do: [ :error | ^ error problems ].
	self fail: 'expected the description to be rejected'.
	^ #(  )

]

{ #category : 'fixtures' }
DdFormSpecLayoutBuilderTest >> registrationFormJson [
	"Gemini, request 1: registration form (grid children: position -> cell for version 2)."

	^ '{"version":2,"root":{"layout":"box","direction":"vertical","name":"mainContainer","props":{"spacing":10},"children":[
{"name":"titleLabel","props":{"label":"Форма реєстрації"},"widget":"label"},
{"name":"nameInput","props":{"placeholder":"Ім''я"},"widget":"textInput"},
{"name":"emailInput","props":{"placeholder":"Email"},"widget":"textInput"},
{"name":"genderLabel","props":{"label":"Стать:"},"widget":"label"},
{"name":"genderGroup","props":{"items":["Чоловіча","Жіноча","Інша"]},"widget":"radioGroup"},
{"name":"hobbyLabel","props":{"label":"Хобі:"},"widget":"label"},
{"children":[
{"name":"hobby1","props":{"label":"Читання"},"widget":"checkbox","constraints":{"cell":[1,1]}},
{"name":"hobby2","props":{"label":"Спорт"},"widget":"checkbox","constraints":{"cell":[2,1]}},
{"name":"hobby3","props":{"label":"Музика"},"widget":"checkbox","constraints":{"cell":[1,2]}},
{"name":"hobby4","props":{"label":"Подорожі"},"widget":"checkbox","constraints":{"cell":[2,2]}}],
"name":"hobbyGrid","layout":"grid"},
{"name":"termsCheckbox","props":{"label":"Згода з умовами"},"widget":"checkbox"},
{"name":"registerButton","props":{"label":"Зареєструватися"},"widget":"button"}]}}'

]

{ #category : 'fixtures' }
DdFormSpecLayoutBuilderTest >> reminderSettingsJson [
	"Gemini, request 4: every remaining widget type, caption/field pairs in horizontal boxes."

	^ '{"version":2,"root":{"layout":"box","direction":"vertical","props":{"spacing":10},"name":"settingsDialog","children":[
{"name":"dialogTitle","props":{"label":"Reminder Settings"},"widget":"label"},
{"layout":"box","direction":"horizontal","props":{"spacing":5},"name":"soundBox","children":[
{"name":"soundLabel","props":{"label":"Sound:"},"widget":"label"},
{"name":"soundComboBox","props":{"items":["Default","Chime","Bell","Beep"],"selected":1},"widget":"comboBox","constraints":{"expand":true}}]},
{"layout":"box","direction":"horizontal","props":{"spacing":5},"name":"volumeBox","children":[
{"name":"volumeLabel","props":{"label":"Volume:"},"widget":"label"},
{"name":"volumeSlider","props":{"value":50,"min":0,"max":100},"widget":"slider","constraints":{"expand":true}}]},
{"layout":"box","direction":"horizontal","props":{"spacing":10},"name":"dateTimeBox","children":[
{"name":"reminderDatePicker","props":{},"widget":"datePicker"},
{"name":"reminderTimePicker","props":{},"widget":"timePicker"}]},
{"name":"repeatRadioGroup","props":{"items":["Never","Daily","Weekly"],"selected":1},"widget":"radioGroup"},
{"layout":"box","direction":"horizontal","props":{"spacing":10},"name":"buttonBox","children":[
{"name":"okButton","props":{"label":"OK"},"widget":"button","constraints":{"expand":true}},
{"name":"cancelButton","props":{"label":"Cancel"},"widget":"button","constraints":{"expand":true}}]}]}}'

]

{ #category : 'helpers' }
DdFormSpecLayoutBuilderTest >> rootFor: aJsonString [
	"Through the real parser: what the designer itself would see."

	| source |
	source := DdFormSpecLayoutBuilder sourceFor: (STONJSON fromString: aJsonString).
	^ (DdLayoutEditor on: source) root

]

{ #category : 'tests - problems' }
DdFormSpecLayoutBuilderTest >> testAllProblemsAreCollected [
	"Not just the first one: the whole list can go back to the model in one retry."

	| problems |
	problems := self problemsFor:
		            '{"version":1,"root":{"layout":"box","children":[{"widget":"spinner","name":"Bad Name"}]}}'.
	self assert: problems size >= 3.
	self assertProblems: problems mention: 'version'.
	self assertProblems: problems mention: 'spinner'.
	self assertProblems: problems mention: 'Bad Name'

]

{ #category : 'tests - editing' }
DdFormSpecLayoutBuilderTest >> testAnotherTypeUnderAnOldNameIsRenamed [

	| builder |
	builder := DdFormSpecLayoutBuilder new.
	builder
		reservedNames: #( 'title' );
		existingWidgets: (Dictionary newFrom: { ('title' -> 'label') }).
	builder sourceFor: (STONJSON fromString:
			 '{"version":2,"root":{"layout":"box","children":[{"widget":"button","name":"title"}]}}').
	self assert: builder widgets first first equals: 'title2'.
	self deny: builder widgets first fourth

]

{ #category : 'tests - building' }
DdFormSpecLayoutBuilderTest >> testCodeChildIsKeptWordForWord [

	| source root |
	source := DdFormSpecLayoutBuilder sourceFor: (STONJSON fromString:
			           '{"version":2,"root":{"layout":"box","children":[{"code":"add: (self extraLayout) expand: false"},{"widget":"button","name":"ok"}]}}').
	self assert: (source includesSubstring: 'self extraLayout').
	root := (DdLayoutEditor on: source) root.
	self assert: root children size equals: 2.
	self assert: root children first addSelector equals: #add:expand:

]

{ #category : 'tests - problems' }
DdFormSpecLayoutBuilderTest >> testCodeMustBeOneMessage [

	self
		assertProblems: (self problemsFor:
				 '{"version":2,"root":{"layout":"box","children":[{"code":"1 +"}]}}')
		mention: 'code'

]

{ #category : 'tests - gemini fixtures' }
DdFormSpecLayoutBuilderTest >> testContactsPaned [

	| root right buttons |
	root := self rootFor: self contactsPanedJson.
	self assert: root class equals: DdPanedNode.
	self assert: root isHorizontal.
	self assert: root children size equals: 2.
	self assert: (root children allSatisfy: [ :each | each class == DdBoxNode ]).
	right := root children second.
	buttons := right children last.
	self assert: buttons isHorizontal.
	self assert: (self namesOf: buttons) equals: #( 'saveButton' 'deleteButton' ).
	"expand: true is Spec's default: written as a plain add:"
	self assert: (root nodeAtPath: #( 1 2 )) addSelector equals: #add:

]

{ #category : 'tests - problems' }
DdFormSpecLayoutBuilderTest >> testDuplicateNames [

	self
		assertProblems: (self problemsFor:
				 '{"version":2,"root":{"layout":"box","children":[{"widget":"button","name":"ok"},{"widget":"label","name":"ok"}]}}')
		mention: 'used twice'

]

{ #category : 'tests - building' }
DdFormSpecLayoutBuilderTest >> testEmptyContainerStillParses [

	| root |
	root := self rootFor:
		        '{"version":2,"root":{"layout":"box","children":[{"layout":"grid","children":[]}]}}'.
	self assert: root children first class equals: DdGridNode

]

{ #category : 'tests - building' }
DdFormSpecLayoutBuilderTest >> testEveryKindOfLayout [

	| root absolute |
	root := self rootFor: '{"version":2,"root":{"layout":"box","children":[
{"layout":"absolute","children":[{"widget":"button","name":"placed","constraints":{"position":[10,20],"extent":[80,25]}}]},
{"layout":"scroll","children":[{"widget":"list","name":"items"}]},
{"layout":"overlay","children":[{"widget":"label","name":"back"},{"widget":"button","name":"badge","constraints":{"hAlign":"end"}}]},
{"layout":"frame","props":{"label":"Group"},"children":[{"widget":"textArea","name":"notes"}]}]}}'.
	self
		assert: (root children collect: [ :each | each class ]) asArray
		equals: { DdAbsoluteNode. DdScrollNode. DdOverlayNode. DdFrameNode }.
	absolute := root children first.
	self
		assert: ((absolute constraintValuesOf: absolute children first) at: #position)
		equals: 10 @ 20.
	self
		assert: ((absolute constraintValuesOf: absolute children first) at: #extent)
		equals: 80 @ 25.
	self
		assert: ((root children third constraintValuesOf: root children third children second)
			 at: #hAlign)
		equals: #end

]

{ #category : 'tests - building' }
DdFormSpecLayoutBuilderTest >> testGeneratedNamesAvoidReservedOnes [

	| builder |
	builder := DdFormSpecLayoutBuilder new.
	builder reservedNames: #( 'button1' ).
	builder sourceFor: (STONJSON fromString:
			 '{"version":2,"root":{"layout":"box","children":[{"widget":"button"}]}}').
	self assert: builder widgets first first equals: 'button2'

]

{ #category : 'tests - building' }
DdFormSpecLayoutBuilderTest >> testGridAlignment [

	| root |
	root := self rootFor:
		        '{"version":2,"root":{"layout":"grid","children":[{"widget":"button","name":"ok","constraints":{"cell":[1,1],"hAlign":"center"}}]}}'.
	self assert: root children first addSelector equals: #add:withConstraints:.
	self assert: ((root constraintValuesOf: root children first) at: #hAlign) equals: #center

]

{ #category : 'tests - problems' }
DdFormSpecLayoutBuilderTest >> testHeightInHorizontalBox [

	self
		assertProblems: (self problemsFor:
				 '{"version":2,"root":{"layout":"box","direction":"horizontal","children":[{"widget":"button","name":"ok","constraints":{"height":30}}]}}')
		mention: 'height'

]

{ #category : 'tests - defaults' }
DdFormSpecLayoutBuilderTest >> testHorizontalBoxSharesTheWidth [

	| row |
	row := (self rootFor: '{"version":2,"root":{"layout":"box","children":[
{"layout":"box","direction":"horizontal","children":[
{"widget":"button","name":"saveButton"},{"widget":"button","name":"clearButton"}]}]}}')
		       children first.
	self
		assert: (row children collect: [ :each | each addSelector ]) asArray
		equals: #( #add: #add: )

]

{ #category : 'tests - building' }
DdFormSpecLayoutBuilderTest >> testLayoutProperties [

	| source |
	source := DdFormSpecLayoutBuilder sourceFor: (STONJSON fromString: '{"version":2,"root":{"layout":"box","props":{"spacing":6,"homogeneous":true},"children":[
{"layout":"grid","props":{"columnSpacing":4,"rowHomogeneous":true},"children":[{"widget":"button","name":"ok","constraints":{"cell":[1,1]}}]},
{"layout":"paned","props":{"positionOfSlider":0.3},"children":[{"widget":"list","name":"left"},{"widget":"list","name":"right"}]}]}}').
	self assert: (source includesSubstring: 'spacing: 6').
	self assert: (source includesSubstring: 'beHomogeneous').
	self assert: (source includesSubstring: 'columnSpacing: 4').
	self assert: (source includesSubstring: 'beRowHomogeneous').
	self assert: (source includesSubstring: 'positionOfSlider: 0.3')

]

{ #category : 'tests - gemini fixtures' }
DdFormSpecLayoutBuilderTest >> testLoginFormSizes [

	| root title remember |
	root := self rootFor: self loginFormJson.
	title := root children first.
	self assert: title addSelector equals: #add:height:.
	self assert: ((root constraintValuesOf: title) at: #height) equals: 30.
	remember := root children at: 4.
	self assert: remember addSelector equals: #add:expand:.
	self assert: ((root constraintValuesOf: remember) at: #expand) equals: false

]

{ #category : 'tests - building' }
DdFormSpecLayoutBuilderTest >> testMissingNamesAreGenerated [

	| root |
	root := self rootFor:
		        '{"version":2,"root":{"layout":"box","children":[{"widget":"button"},{"widget":"button","name":"button1"}]}}'.
	self assert: (self namesOf: root) equals: #( 'button2' 'button1' )

]

{ #category : 'tests - defaults' }
DdFormSpecLayoutBuilderTest >> testOnlyContentGrowsInAVerticalBox [

	| root |
	root := self rootFor: '{"version":2,"root":{"layout":"box","children":[
{"widget":"label","name":"notesLabel","props":{"text":"Notes"}},
{"widget":"textArea","name":"notesArea"},
{"layout":"box","direction":"horizontal","children":[{"widget":"button","name":"saveButton"}]},
{"widget":"list","name":"items"},
{"widget":"comboBox","name":"mood"}]}}'.
	self
		assert: (root children collect: [ :each | each addSelector ]) asArray
		equals: #( #add:expand: #add: #add:expand: #add: #add:expand: )

]

{ #category : 'tests - editing' }
DdFormSpecLayoutBuilderTest >> testOtherIsKeptOnlyWhenItExists [

	| builder |
	builder := DdFormSpecLayoutBuilder new.
	builder
		reservedNames: #( 'picker' );
		existingWidgets: (Dictionary newFrom: { ('picker' -> 'other') }).
	builder sourceFor: (STONJSON fromString:
			 '{"version":2,"root":{"layout":"box","children":[{"widget":"other","name":"picker"}]}}').
	self assert: builder widgets first fourth.
	self
		assertProblems: (self problemsFor:
				 '{"version":2,"root":{"layout":"box","children":[{"widget":"other","name":"ghost"}]}}')
		mention: 'other'

]

{ #category : 'tests - problems' }
DdFormSpecLayoutBuilderTest >> testOverlappingGridCells [

	self
		assertProblems: (self problemsFor:
				 '{"version":2,"root":{"layout":"grid","children":[
{"widget":"button","name":"a","constraints":{"cell":[1,1],"span":[2,1]}},
{"widget":"button","name":"b","constraints":{"cell":[2,1]}}]}}')
		mention: 'already taken'

]

{ #category : 'tests - problems' }
DdFormSpecLayoutBuilderTest >> testPanedNeedsTwoChildren [

	self
		assertProblems: (self problemsFor:
				 '{"version":2,"root":{"layout":"paned","children":[{"widget":"list","name":"items"}]}}')
		mention: 'exactly 2'

]

{ #category : 'tests - problems' }
DdFormSpecLayoutBuilderTest >> testPositionOutsideGrid [
	"A grid cell asked of a box child: the box's own list of constraints refuses it."

	self
		assertProblems: (self problemsFor:
				 '{"version":2,"root":{"layout":"box","children":[{"widget":"button","name":"ok","constraints":{"cell":[1,1]}}]}}')
		mention: 'cell'

]

{ #category : 'tests - gemini fixtures' }
DdFormSpecLayoutBuilderTest >> testRegistrationForm [

	| root grid |
	root := self rootFor: self registrationFormJson.
	self assert: root class equals: DdBoxNode.
	self deny: root isHorizontal.
	self
		assert: (self namesOf: root)
		equals: #( 'titleLabel' 'nameInput' 'emailInput' 'genderLabel' 'genderGroup' 'hobbyLabel'
			   'hobby1' 'hobby2' 'hobby3' 'hobby4' 'termsCheckbox' 'registerButton' ).
	grid := root children at: 7.
	self assert: grid class equals: DdGridNode.
	self
		assert: (grid children collect: [ :each | each gridPosition ]) asArray
		equals: { 1 @ 1. 2 @ 1. 1 @ 2. 2 @ 2 }

]

{ #category : 'tests - gemini fixtures' }
DdFormSpecLayoutBuilderTest >> testReminderSettings [

	| root |
	root := self rootFor: self reminderSettingsJson.
	self
		assert: (root children select: [ :each |
			 each class == DdBoxNode and: [ each isHorizontal ] ]) size
		equals: 4.
	self
		assert: (self namesOf: root)
		equals: #( 'dialogTitle' 'soundLabel' 'soundComboBox' 'volumeLabel' 'volumeSlider'
			   'reminderDatePicker' 'reminderTimePicker' 'repeatRadioGroup' 'okButton' 'cancelButton' )

]

{ #category : 'tests - building' }
DdFormSpecLayoutBuilderTest >> testSourceFor [
	"Source is a default layout method."

	| source |
	source := DdFormSpecLayoutBuilder sourceFor:
		          (STONJSON fromString: self loginFormJson).
	self assert: (RBParser parseMethod: source) selector equals: #defaultLayout

]

{ #category : 'tests - defaults' }
DdFormSpecLayoutBuilderTest >> testStatedExpandWins [

	| root |
	root := self rootFor: '{"version":2,"root":{"layout":"box","children":[
{"widget":"label","name":"bigLabel","constraints":{"expand":true}},
{"widget":"textArea","name":"smallArea","constraints":{"expand":false}}]}}'.
	self
		assert: (root children collect: [ :each | each addSelector ]) asArray
		equals: #( #add: #add:expand: )

]

{ #category : 'tests - building' }
DdFormSpecLayoutBuilderTest >> testStyleAndPropsBecomeSettings [

	| builder settings |
	builder := DdFormSpecLayoutBuilder new.
	builder sourceFor: (STONJSON fromString:
			 '{"version":2,"root":{"layout":"box","children":[{"widget":"button","name":"ok","props":{"label":"OK"},"style":{"fontSize":14,"bold":true,"italic":false}}]}}').
	settings := builder widgets first third.
	self assert: (settings includes: { 'label:'. 'OK'. #string }).
	self assert: (settings includes: { 'fontSize:'. 14. #number }).
	self assert: (settings includes: { 'bold'. true. #flag }).
	self deny: (settings anySatisfy: [ :each | each first = 'italic' ])

]

{ #category : 'tests - problems' }
DdFormSpecLayoutBuilderTest >> testTheModelChecksTheValues [
	"The node's own check (DdConstraintProperty>>validate:) refuses it; its text is the problem."

	self
		assertProblems: (self problemsFor:
				 '{"version":2,"root":{"layout":"grid","children":[{"widget":"button","name":"ok","constraints":{"cell":[1,1],"hAlign":"middle"}}]}}')
		mention: 'align'

]

{ #category : 'tests - problems' }
DdFormSpecLayoutBuilderTest >> testUnknownLayoutProperty [

	self
		assertProblems: (self problemsFor:
				 '{"version":2,"root":{"layout":"box","props":{"columns":2},"children":[]}}')
		mention: 'columns'

]

{ #category : 'tests - problems' }
DdFormSpecLayoutBuilderTest >> testUnknownWidgetType [

	self
		assertProblems: (self problemsFor:
				 '{"version":2,"root":{"layout":"box","children":[{"widget":"spinner","name":"spin"}]}}')
		mention: 'spinner'

]

{ #category : 'tests - editing' }
DdFormSpecLayoutBuilderTest >> testWidgetThatStaysKeepsItsName [

	| builder |
	builder := DdFormSpecLayoutBuilder new.
	builder
		reservedNames: #( 'title' 'other' );
		existingWidgets: (Dictionary newFrom: { ('title' -> 'label') }).
	builder sourceFor: (STONJSON fromString:
			 '{"version":2,"root":{"layout":"box","children":[{"widget":"label","name":"title","props":{"text":"New"}}]}}').
	self assert: builder widgets first first equals: 'title'.
	self assert: builder widgets first fourth

]

{ #category : 'tests - problems' }
DdFormSpecLayoutBuilderTest >> testWrongChildCount [

	self
		assertProblems: (self problemsFor:
				 '{"version":2,"root":{"layout":"box","children":[{"layout":"scroll","children":[]}]}}')
		mention: 'exactly 1'

]
