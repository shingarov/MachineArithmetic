Class {
	#name : #EFun,
	#superclass : #'ΛExpression',
	#instVars : [
		'bind',
		'expr'
	],
	#category : #SpriteLang
}

{ #category : #'instance creation' }
EFun class >> bind: b expr: e [
	^self basicNew 
		bind: b;
		expr: e;
		yourself 
]

{ #category : #'instance creation' }
EFun class >> mkEFun: binds expr: expr [
	^binds reversed inject: expr into: [ :e :b | self bind: b expr: e ]
]

{ #category : #Visitable }
EFun >> accept: aVisitor [
	^self copy
		"bind stays"
		expr: (expr accept: aVisitor);
		yourself
]

{ #category : #accessing }
EFun >> bind [
	^ bind
]

{ #category : #accessing }
EFun >> bind: anObject [
	bind := anObject
]

{ #category : #verification }
EFun >> check: Γ rtype: f [
" 
      Γ, x:s[y:=x] ⊦ e <== t[y:=x]
      ---------------------------- [Chk-Lam]
      Γ ⊦ λx.e <== y:s -> t
"
	| bx x e  y s t  s′ t′  Γ′  c |
	bx := bind. x := bx id. e := expr.
	(f isKindOf: RRTy_OCons) ifTrue: [ self shouldBeImplemented ].
	(f isKindOf: TFun) ifFalse: [ ^super check: Γ rtype: f ].
	y := f x. s := f s. t := f t.

	s′ := s subst: y with: x.
	t′ := t subst: y with: x.
	
	Γ′ := Γ extEnv: x rtype: s′.
	c := e check: Γ′ rtype: t′.
	^s cAll: x cstr: c
]

{ #category : #printing }
EFun >> collectBindersGo: bs [
"
go bs (Lam bind expr) = go (bind:bs) expr
"
	^expr collectBindersGo: {bind}, bs
]

{ #category : #polymorphism }
EFun >> elabC: Γ rtype: st [
	| b e s t e′ |
	(st isKindOf: TFun) ifFalse: [
		(st isKindOf: RRTy_OCons) ifFalse: [ self shouldBeImplemented. "what what?" ].
	
	"JUST FOR EXPERIMENT!!!"
	b := bind. e := expr. s := st ty s. t := st ty t.
	e′ := e elabC: (Γ extEnv: b id rtype: s) rtype: t.
	^EFun bind: b expr: e′	
		
	].
	b := bind. e := expr. s := st s. t := st t.
	e′ := e elabC: (Γ extEnv: b id rtype: s) rtype: t.
	^EFun bind: b expr: e′
]

{ #category : #accessing }
EFun >> expr [
	^ expr
]

{ #category : #accessing }
EFun >> expr: anObject [
	expr := anObject
]

{ #category : #'as yet unclassified' }
EFun >> goSubsTyExpr: su [ 
	^EFun bind: bind expr: (expr goSubsTyExpr: su)
]

{ #category : #GT }
EFun >> gtChildren [
	^ { expr }
]

{ #category : #printing }
EFun >> printOn: aStream [
"
Cf. GHC compiler/GHC/Core/Ppr.hs:
ppr_expr add_par expr@(Lam _ _)
"
	| binders_body binders body |
	binders_body := self collectBinders. binders := binders_body key. body := binders_body value.
	aStream nextPutAll: 'λ'.
	binders
		do: [ :eachBind | aStream nextPutAll: eachBind id ]
		separatedBy: [ aStream nextPut: $, ].
	aStream nextPutAll: '. '.
	body printOn: aStream
]

{ #category : #'as yet unclassified' }
EFun >> renameTy: ty metric: m [
	| x y s′ t′ m′ t′′_m′′ t′′ m′′ |
	(ty isKindOf: TFun) ifFalse: [ ^super renameTy: ty metric: m ].
	x := bind id. y:= ty x.
	s′ := ty s subst: y _: x.
	t′ := ty t subst: y _: x.
	m′ := m subst: y _: x.

	t′′_m′′ := expr renameTy: t′ metric: m′.  t′′ := t′′_m′′ key. m′′ := t′′_m′′ value.
	^(TFun x: x s: s′ t: t′′) -> m′′
]

{ #category : #printing }
EFun >> spriteOn: stream indent: level [
	| efun args body |

	args := OrderedCollection new: 3.
	efun := self.
	[ efun isKindOf: EFun ] whileTrue:[
		args add: efun bind id.
		efun := efun expr.
	].
	body := efun.

	stream nextPut:$(.
	args do:[:arg|stream nextPutAll: arg] separatedBy:[stream nextPutAll:', '].
	stream nextPut:$).

	stream nextPutAll: ' => {'; cr.
	stream next: (level + 1) * 4 put: Character space.
	body spriteOn: stream indent: level + 1.
	stream cr; nextPutAll: '}'.
]

{ #category : #'α-renaming' }
EFun >> uniq2: α [
	| id id′ α′ |

	id  := bind id.
	id′ := α makeUnique: id.
	α′  := α extMap: id to: id′.

	^self class
		bind: (bind uniq2: α′)
		expr: (expr uniq2: α′)
]
