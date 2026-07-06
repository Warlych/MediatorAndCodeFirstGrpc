˚
=/Users/warlych/dotnet/MediatorAndCodeFirstGrpc/VSA/Program.cs
var		 
builder		 
=		 
WebApplication		 
.		 
CreateBuilder		 *
(		* +
args		+ /
)		/ 0
;		0 1
builder 
. 
Services 
. 
AddSingleton 
< 

MemoryList (
>( )
() *
)* +
;+ ,
builder 
. 
Services 
. 
AddMediator 
( 
x 
=> !
{ 
x 
. 
ServiceLifetime 
= 
ServiceLifetime '
.' (
Scoped( .
;. /
} 
) 
; 
builder 
. 
Services 
. 
	AddScoped 
( 
typeof !
(! "
IPipelineBehavior" 3
<3 4
,4 5
>5 6
)6 7
,7 8
typeof9 ?
(? @
LoggingBehaviour@ P
<P Q
,Q R
>R S
)S T
)T U
;U V
var 
app 
= 	
builder
 
. 
Build 
( 
) 
; 
var 
endpointTypes 
= 
Assembly 
.  
GetExecutingAssembly 1
(1 2
)2 3
. 
GetTypes %
(% &
)& '
. 
Where "
(" #
x# $
=>% '
x( )
is* ,
{- .

IsAbstract/ 9
:9 :
false; @
,@ A
IsInterfaceB M
:M N
falseO T
}U V
&&( *
typeof+ 1
(1 2"
IEndpointConfiguration2 H
)H I
.I J
IsAssignableFromJ Z
(Z [
x[ \
)\ ]
)] ^
. 
OrderBy $
($ %
x% &
=>' )
x* +
.+ ,
FullName, 4
)4 5
;5 6
foreach 
( 	
var	 
endpointType 
in 
endpointTypes *
)* +
{ 
var 
endpoint 
= 
( "
IEndpointConfiguration *
)* +
	Activator+ 4
.4 5
CreateInstance5 C
(C D
endpointTypeD P
)P Q
!Q R
;R S
endpoint 
. 
Map 
( 
app 
) 
; 
}   
app"" 
."" 
MapGet"" 

(""
 
$str"" 
,"" 
async## 
(## 
	IMediator## 
mediator## $
)##$ %
=>##& (
{$$ 
var%% 
result%% 
=%% 
await%% !
mediator%%" *
.%%* +
Send%%+ /
(%%/ 0
new%%0 3
GetAllNotesQuery%%4 D
(%%D E
)%%E F
)%%F G
;%%G H
return'' 
result'' 
;'' 
}(( 
)(( 
;(( 
await** 
app** 	
.**	 

RunAsync**
 
(** 
)** 
;** Î
Y/Users/warlych/dotnet/MediatorAndCodeFirstGrpc/VSA/PipelineBehaviours/LoggingBehaviour.cs
	namespace 	
VSA
 
. 
PipelineBehaviours  
;  !
public 
sealed 
class 
LoggingBehaviour $
<$ %
TRequest% -
,- .
	TResponse/ 8
>8 9
:: ;
IPipelineBehavior< M
<M N
TRequestN V
,V W
	TResponseX a
>a b
where 	
TRequest
 
: 
IMessage 
{ 
public 

async 
	ValueTask 
< 
	TResponse $
>$ %
Handle& ,
(, -
TRequest- 5
message6 =
,= >"
MessageHandlerDelegate? U
<U V
TRequestV ^
,^ _
	TResponse` i
>i j
nextk o
,o p
CancellationToken	q Ç
cancellationToken
É î
)
î ï
{		 
Console

 
.

 
	WriteLine

 
(

 
$"

 
{

 
DateTime

 %
.

% &
Now

& )
}

) *
$str

* 8
{

8 9
message

9 @
.

@ A
GetType

A H
(

H I
)

I J
.

J K
Name

K O
}

O P
"

P Q
)

Q R
;

R S
return 
await 
next 
( 
message !
,! "
cancellationToken# 4
)4 5
;5 6
} 
} ˇ
O/Users/warlych/dotnet/MediatorAndCodeFirstGrpc/VSA/Infrastructure/MemoryList.cs
	namespace 	
VSA
 
. 
Infrastructure 
; 
public 
sealed 
class 

MemoryList 
{ 
public 

List 
< 
Note 
> 
Notes 
{ 
get !
;! "
}# $
=% &
[' (
]( )
;) *
} ç
W/Users/warlych/dotnet/MediatorAndCodeFirstGrpc/VSA/Features/Notes/GetAll/GetAllNotes.cs
	namespace 	
VSA
 
. 
Features 
. 
Notes 
. 
GetAll #
;# $
public 
record 
GetAllNotesQuery 
( 
)  
:! "
IQuery# )
<) *
List* .
<. /
Note/ 3
>3 4
>4 5
;5 6
public		 
sealed		 
class		 #
GetAllNotesQueryHandler		 +
:		, -
IQueryHandler		. ;
<		; <
GetAllNotesQuery		< L
,		L M
List		N R
<		R S
Note		S W
>		W X
>		X Y
{

 
private 
readonly 

MemoryList 
_memoryList  +
;+ ,
public 
#
GetAllNotesQueryHandler "
(" #

MemoryList# -

memoryList. 8
)8 9
{ 
_memoryList 
= 

memoryList  
;  !
} 
public 

	ValueTask 
< 
List 
< 
Note 
> 
>  
Handle! '
(' (
GetAllNotesQuery( 8
query9 >
,> ?
CancellationToken@ Q
cancellationTokenR c
)c d
{ 
return 
	ValueTask 
. 

FromResult #
(# $
_memoryList$ /
./ 0
Notes0 5
)5 6
;6 7
} 
} ê 
W/Users/warlych/dotnet/MediatorAndCodeFirstGrpc/VSA/Features/Notes/Create/CreateNotes.cs
	namespace 	
VSA
 
. 
Features 
. 
Notes 
. 
Create #
;# $
public		 
class		 
CreateNoteValidator		  
{

 
public 

bool 
Validate 
( 
) 
{ 
return 
true 
; 
} 
} 
public 
record 
CreateNoteCommand 
(  
string  &
Text' +
)+ ,
:- .
ICommand/ 7
<7 8
Note8 <
>< =
;= >
public 
sealed 
class $
CreateNoteCommandHandler ,
:- .
ICommandHandler/ >
<> ?
CreateNoteCommand? P
,P Q
NoteR V
>V W
{ 
private 
readonly 

MemoryList 
_memoryList  +
;+ ,
private 
readonly 

IPublisher 

_publisher  *
;* +
public 
$
CreateNoteCommandHandler #
(# $

MemoryList$ .

memoryList/ 9
,9 :

IPublisher; E
	publisherF O
)O P
{ 
_memoryList 
= 

memoryList  
;  !

_publisher 
= 
	publisher 
; 
} 
public 

async 
	ValueTask 
< 
Note 
>  
Handle! '
(' (
CreateNoteCommand( 9
command: A
,A B
CancellationTokenC T
cancellationTokenU f
)f g
{ 
if   

(   
new   
CreateNoteValidator   #
(  # $
)  $ %
.  % &
Validate  & .
(  . /
)  / 0
)  0 1
{!! 	
}## 	
var%% 
rnd%% 
=%% 
new%% 
Random%% 
(%% 
)%% 
;%% 
var'' 
note'' 
='' 
new'' 
Note'' 
('' 
rnd'' 
.''  
Next''  $
(''$ %
$num''% &
,''& '
$num''( +
)''+ ,
,'', -
command''. 5
.''5 6
Text''6 :
,'': ;
DateTime''< D
.''D E
UtcNow''E K
,''K L
null''M Q
)''Q R
;''R S
_memoryList)) 
.)) 
Notes)) 
.)) 
Add)) 
()) 
note)) "
)))" #
;))# $
await++ 

_publisher++ 
.++ 
Publish++  
(++  !
new++! $
NoteCreatedEvent++% 5
(++5 6
note++6 :
.++: ;
Id++; =
)++= >
,++> ?
cancellationToken++@ Q
)++Q R
;++R S
return-- 
note-- 
;-- 
}.. 
}// 
public11 
class11 
CreateNoteEndpoint11 
:11  !"
IEndpointConfiguration11" 8
{22 
public33 

void33 
Map33 
(33 
WebApplication33 "
app33# &
)33& '
{44 
app55 
.55 
MapPost55 
(55 
$str55 
,55  
async55! &
(55' (
CreateNoteCommand55( 9
request55: A
,55A B
	IMediator55C L
mediator55M U
)55U V
=>55W Y
{66 	
var77 
result77 
=77 
await77 
mediator77 '
.77' (
Send77( ,
(77, -
request77- 4
)774 5
;775 6
return99 
result99 
;99 
}:: 	
)::	 

;::
 
};; 
}<< ä
i/Users/warlych/dotnet/MediatorAndCodeFirstGrpc/VSA/Features/Book/EventHandlers/NoteCreatedEventHandler.cs
	namespace 	
VSA
 
. 
Features 
. 
Book 
. 
EventHandlers )
;) *
public 
sealed 
class #
NoteCreatedEventHandler +
:, - 
INotificationHandler. B
<B C
NoteCreatedEventC S
>S T
{ 
public 

async 
	ValueTask 
Handle !
(! "
NoteCreatedEvent" 2
notification3 ?
,? @
CancellationTokenA R
cancellationTokenS d
)d e
{		 
Console

 
.

 
	WriteLine

 
(

 
$"

 
$str

 -
{

- .
notification

. :
.

: ;
Id

; =
}

= >
$str

> F
"

F G
)

G H
;

H I
} 
} Ô
A/Users/warlych/dotnet/MediatorAndCodeFirstGrpc/VSA/Domain/Note.cs
	namespace 	
VSA
 
. 
Domain 
; 
public 
sealed 
record 
Note 
( 
int 
Id 

,
 
string 

Text 
, 
DateTime 
	CreatedAt 
, 
DateTime 
? 
	UpdatedAt 
) 
; È
P/Users/warlych/dotnet/MediatorAndCodeFirstGrpc/VSA/Contracts/NoteCreatedEvent.cs
	namespace 	
VSA
 
. 
	Contracts 
; 
public 
record 
NoteCreatedEvent 
( 
int "
Id# %
)% &
:' (
INotification) 6
;6 7ë
S/Users/warlych/dotnet/MediatorAndCodeFirstGrpc/VSA/Common/IEndpointConfiguration.cs
	namespace 	
VSA
 
. 
Common 
; 
public 
	interface "
IEndpointConfiguration '
{ 
void 
Map	 
( 
WebApplication 
app 
)  
;  !
} 