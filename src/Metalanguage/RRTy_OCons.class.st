"
See LH-Proper because this does not exist in upstream Sprite.

data RType c tv r
  = ...
  | RRTy  {
      rt_env   :: ![(Symbol, RType c tv r)]
    , rt_ref   :: !r
    , rt_obl   :: !Oblig
    , rt_ty    :: !(RType c tv r)
    }

--------------------------------------------------------------------------------
-- | Different kinds of Check ""Obligations"" ------------------------------------
--------------------------------------------------------------------------------
data Oblig
  = OTerm -- ^ Obligation that proves termination
  | OInv  -- ^ Obligation that proves invariants
  | OCons -- ^ Obligation that proves subtyping constraints
Cf. liquidhaskell/src/Language/Haskell/Liquid/Types/Errors.hs
"
Class {
	#name : #'RRTy_OCons',
	#superclass : #RType,
	#instVars : [
		'env',
		'ty'
	],
	#category : #Metalanguage
}

{ #category : #'instance creation' }
RRTy_OCons class >> env: env ty: ty [
	^self basicNew
		env: env;
		ty: ty;
		yourself
]

{ #category : #Functor }
RRTy_OCons >> collect: f [
	^self class
		env: (env collectAssociations: [ :x :t | x -> (t collect: f) ])
		ty: (ty collect: f)
]

{ #category : #accessing }
RRTy_OCons >> env [
	^ env
]

{ #category : #accessing }
RRTy_OCons >> env: anObject [
	env := anObject
]

{ #category : #accessing }
RRTy_OCons >> envProper [
	^env allButLast: 2
]

{ #category : #'as yet unclassified' }
RRTy_OCons >> freeTVarsGo [
"
freeTyVars (RRTy e _ _ t)  = L.nub $ concatMap freeTyVars (t:(snd <$> e))
Cf. LH-proper RefType.hs
"
	^#freeTVarsGo concatMap: {ty} asSet, (#value ⊛ env)
]

{ #category : #'as yet unclassified' }
RRTy_OCons >> fresh: Γ [
	^self class
		env: env
		ty: (ty fresh: Γ)
]

{ #category : #printing }
RRTy_OCons >> printOn: aStream [
"
{x₁ :: t₁, x₂ :: t₂ |- tl <: tr} => ty
Cf. liquidhaskell/src/Language/Haskell/Liquid/Types/PrettyPrint.hs

Representation in env is:
+----------+----------+-----+-------------+-------------+
|  x₁->t₁  |  x₂->t₂  | ... |  namel->tl  |  namer->tr  |
+----------+----------+-----+-------------+-------------+
where namel and namer are always 'LIQUID$dummy'
"
	self envProper do: [ :x_t |
			aStream nextPutAll: x_t key.
			aStream nextPutAll: ' :: '.
			x_t value printOn: aStream
		] separatedBy: [
			aStream nextPutAll: ', '
		].
	aStream nextPutAll: ' ⊢ '.
	self tl printOn: aStream.
	aStream nextPutAll: ' ≺: '.
	self tr printOn: aStream.
	aStream nextPutAll: ' =>'; crlf.
	ty printOn: aStream.
]

{ #category : #'sort algebra' }
RRTy_OCons >> rTypeSort [
	^ty rTypeSort
]

{ #category : #'as yet unclassified' }
RRTy_OCons >> refactorAppR: anEvalEnv [
	^self class
		env: (env collectAssociations: [ :eachKey :eachValue | eachKey -> (eachValue refactorAppR: anEvalEnv) ])
		ty: (ty refactorAppR: anEvalEnv)
]

{ #category : #'as yet unclassified' }
RRTy_OCons >> splitConstraints [
	| css_t′ css t′ |
	css_t′ := ty splitConstraints. css := css_t′ first. t′ := css_t′ second.
	^{ {env}, css . t′ }
]

{ #category : #'as yet unclassified' }
RRTy_OCons >> subsTy: su [
	su ifNotEmpty: [ self shouldBeImplemented ].
	^self
]

{ #category : #accessing }
RRTy_OCons >> tl [
	^env nextToLast value
]

{ #category : #accessing }
RRTy_OCons >> tr [
	^env last value
]

{ #category : #accessing }
RRTy_OCons >> ty [
	^ ty
]

{ #category : #accessing }
RRTy_OCons >> ty: anObject [
	ty := anObject
]

{ #category : #'α-renaming' }
RRTy_OCons >> uniq2: α [
	^self class
		env: (env collectAssociations: [ :eachKey :eachValue | eachKey -> (eachValue uniq2: α) ])
		ty: (ty uniq2: α)
]
