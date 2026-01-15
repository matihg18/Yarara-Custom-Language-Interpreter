unit AnalizadorLexico;

interface

uses
  crt, ManejoArchivo;

const
   MaxSim=16;

type
  TipoSimboloGramatical= (Tprograma, Tid, Tpycom, Tabrellave, Tcierrallave, Tpunto, Tsea, Tdospuntos, Treal, Tabrecorchete, Tcreal, Tampersand, Tcierracorchete,
                           Tasig, Timprimir, Tabreparentesis, Tcierraparentesis, Tentrada, Tcoma, Tconstcad, Tsuma, Tresta, Tsumamat, Trestamat, Tmultiplicacion,
                           Tmultiplicacionmat, Tdivision, Ttrasponer, Tpotencia, Tfil, Tcol, Tsi, Tentonces, Tsino, Tmientras, Thacer, Tor, Tand, Tnot, Toprel,
                           pesos, error, Vprogram, Vdecvar, Vcuerpodecvar, Vvariable, Vmatvar, Vcuerpo,Vsentencia, Vasignacion, Vescritura, Vlista,
                           Vlectura,  Vexpnum,  Vexpnum1,  Vexpnum2, Vexpnum3, Vconstmat, Vfilas, Velemfila, Vfuntam, Vcondicional,
                           Vciclo, Vcondicion, Vcondicion1, Vcondicion2, Vcondicion3, Va, Vb, Vc, Vd, Vf, Vg, Vh, Vi,Vj, Vk, Vm,Vn, Vp, Vq, Vr, Vs);
  TElemTS= record
    compLex:TipoSimboloGramatical;
    Lexema:string;
  end;
  TablaDeSimbolos= record
    elem:array[1..MaxSim]of TElemTS;
    cant:0..maxsim;
  end;

Procedure Inicializar_TS(var TS:TablaDeSimbolos);
Procedure ObtenerSiguienteCompLex(Var Fuente:FileOfChar;Var Control:Longint; Var CompLex:TipoSimboloGramatical;Var Lexema:String;Var TS:TablaDeSimbolos);

implementation

Procedure MensajeErrorLexico;
Begin
  TextColor(red);
  Write('ERROR LEXICO');
  readkey;
  Halt;
end;

Procedure InstalarEnTS(Lexema:String;Var TS:TablaDeSimbolos;CompLex:TipoSimboloGramatical);
var
  p:integer;
begin
  p:=1;
  while TS.elem[p].Lexema <> '' do
  begin
    p:= p+1;
  end;
  TS.elem[p].compLex:= CompLex;
  TS.elem[p].Lexema:= Lexema;
end;

Procedure Inicializar_TS(var TS:TablaDeSimbolos);
var
  i:integer;
  Complex:tiposimbologramatical;
  str:string;
begin
  for i:=1 to MaxSim do
  begin
    TS.elem[i].Lexema:= '';
  end;
  InstalarEnTS('and',TS,Tand);
  InstalarEnTS('col',TS,Tcol);
  InstalarEnTS('entonces',TS,Tentonces);
  InstalarEnTS('entrada',TS,Tentrada);
  InstalarEnTS('fil',TS,Tfil);
  InstalarEnTS('hacer',TS,Thacer);
  InstalarEnTS('imprimir',TS,Timprimir);
  InstalarEnTS('mientras',TS,Tmientras);
  InstalarEnTS('not',TS,Tnot);
  InstalarEnTS('or',TS,Tor);
  InstalarEnTS('programa',TS,Tprograma);
  InstalarEnTS('real',TS,Treal);
  InstalarEnTS('sea',TS,Tsea);
  InstalarEnTS('si',TS,Tsi);
  InstalarEnTS('sino',TS,Tsino);
  InstalarEnTS('trasponer',TS,Ttrasponer);
end;

Procedure ObtenerLexema(var Lexema:string; Var Fuente:FileOfChar; var Control:Longint; var ControlFinal:Longint);
var
  Car:char;
  Pos:Longint;
begin
  Lexema:= '';
  Pos:=Control;
  while (Pos<ControlFinal) do
  begin
    LeerCar(Fuente,Pos,Car);
    Lexema:= Lexema + car;
    Pos:= Pos + 1;
  end;
  Control:= Pos;
end;

Function EsIdentificador(Var Fuente:FileOfChar;var Control:Longint;var Lexema:String):Boolean;
Const
  q0=0;
  F=[3];
Type
  Sigma=(Letra, Digito, _, Otro);
  Q=0..3;
  TipoDelta=Array[Q,Sigma] of Q;
Var
  ControlAux:Longint;
  EstadoActual:Q;
  Delta:TipoDelta;
  Car:char;
Function CarASimb(Car:char):Sigma;
begin
  case Car of
    'a'..'z':CarASimb:=Letra;
    'A'..'Z':CarASimb:=Letra;
    '0'..'9':CarASimb:=Digito;
    '_':CarASimb:=_;
  else CarASimb:=Otro
  end;
end;
begin
  Delta[0,Letra]:=1;
  Delta[0,Digito]:=2;
  Delta[0,_]:=2;
  Delta[0,Otro]:=2;
  Delta[1,Digito]:=1;
  Delta[1,Letra]:=1;
  Delta[1,_]:=1;
  Delta[1,Otro]:=3;
  EstadoActual:=q0;
  ControlAux:= Control-1;
  while (EstadoActual<>2) and (EstadoActual<>3)  do
  begin
    ControlAux:= ControlAux+1;
    LeerCar(Fuente, ControlAux, Car);
    EstadoActual:=Delta [EstadoActual,CarASimb(Car)];
  end;
  if (EstadoActual in F) then
  begin
    ObtenerLexema(Lexema,Fuente,Control,ControlAux);
    Control:= ControlAux;
    EsIdentificador:= True;
  end
  else EsIdentificador:= False;
End;

Function EsConstanteReal(VAR Fuente:FileOfChar;var Control:Longint;var Lexema:String):Boolean;
Const
  q0=0;
  F=[5];
Type
  Sigma=(Numero,Punto,Otro);
  Q=0..5;
  TipoDelta=Array[Q,Sigma] of Q;
Var
  ControlAux:Longint;
  EstadoActual:Q;
  Delta:TipoDelta;
  Car:char;
Function CarASimb(Car:char):Sigma;
begin
  case Car of
    '0'..'9':CarASimb:=Numero;
    '.':CarASimb:=Punto;
  else CarASimb:=Otro
end;
end;
begin
  Delta[0,Numero]:=1;
  Delta[0,Punto]:=4;
  Delta[0,Otro]:=4;
  Delta[1,Numero]:=1;
  Delta[1,Punto]:=2;
  Delta[1,Otro]:=5;
  Delta[2,Numero]:=3;
  Delta[2,Punto]:=4;
  Delta[2,Otro]:=4;
  Delta[3,Numero]:=3;
  Delta[3,Punto]:=4;
  Delta[3,Otro]:=5;
  EstadoActual:=q0;
  ControlAux:= Control-1;
  while (EstadoActual<>5) and (EstadoActual<>4) do
  begin
    ControlAux:= ControlAux+1;
    LeerCar(Fuente, ControlAux, Car);
    EstadoActual:=Delta [EstadoActual,CarASimb(Car)];
  end;
  if (EstadoActual in F) then
  begin
    ObtenerLexema(Lexema,Fuente,Control,ControlAux);
    Control:= ControlAux;
    EsConstanteReal:= True;
  end else EsConstanteReal:= False;
end;

Function EsCadena(var Fuente:FileOfChar;var Control:Longint;var Lexema:String):Boolean;
Const
  q0=0;
  F=[3];
Type
  Sigma=(Comillas, Otro, FinalArchivo);
  Q=0..3;
  TipoDelta=Array[Q,Sigma] of Q;
Var
  ControlAux:Longint;
  EstadoActual:Q;
  Delta:TipoDelta;
  Car:char;
Function CarASimb(Car:char):Sigma;
begin
  case Car of
    '"':CarASimb:=Comillas;
    #0:CarASimb:=FinalArchivo;
  else CarASimb:=Otro
  end;
end;
begin
  Delta[0,Comillas]:=1;
  Delta[0,Otro]:=2;
  Delta[1,Comillas]:=3;
  Delta[1,Otro]:=1;
  Delta[1,FinalArchivo]:=2;
  EstadoActual:=q0;
  ControlAux:= Control;
  while (EstadoActual<>2) and (EstadoActual<>3)  do
  begin
    LeerCar(Fuente, ControlAux, Car);
    EstadoActual:=Delta [EstadoActual,CarASimb(Car)];
    ControlAux:= ControlAux+1;
  end;
  if (EstadoActual in F) then
  begin
    ObtenerLexema(Lexema,Fuente,Control,ControlAux);
    Control:= ControlAux;
    EsCadena:= True;
  end
  else EsCadena:= False;
end;

Function EsSimboloEspecial(VAR Fuente:FileOfChar;var Control:Longint;var Lexema:String;Var CompLex:TipoSimboloGramatical):Boolean;
var
  Car:char;
begin
  LeerCar(Fuente, Control, Car);
  EsSimboloEspecial:=True;
  lexema:='';
  case Car of
  ';':CompLex:=Tpycom;
  ',':CompLex:=Tcoma;
  '.':CompLex:=Tpunto;
  ':':begin
    complex:=Tdospuntos;
    lexema:=car;
    control:=control+1;
    LeerCar(Fuente,Control,Car);
    if car='=' then
    begin
      complex:=Tasig;
      lexema:=lexema+car;
    end
    else control:=control-1;
  end;
  '+':begin
    complex:=Tsuma;
    lexema:=car;
    control:=control+1;
    LeerCar(Fuente,Control,Car);
    if car='#' then
    begin
      complex:=Tsumamat;
      lexema:=lexema+car;
    end
    else control:=control-1;
  end;
  '-':begin
    complex:=Tresta;
    lexema:=car;
    control:=control+1;
    LeerCar(Fuente,Control,Car);
    if car='#' then
    begin
      complex:=Trestamat;
      lexema:=lexema+car;
    end
    else control:=control-1;
  end;
  '*':begin
    complex:=Tmultiplicacion;
    lexema:=car;
    control:=control+1;
    LeerCar(Fuente,Control,Car);
    if car='#' then
    begin
      complex:=Tmultiplicacionmat;
      lexema:=lexema+car;
    end
    else control:=control-1;
  end;
  '/':CompLex:=Tdivision;
  '^':CompLex:=Tpotencia;
  '=':CompLex:=Toprel;
  '<':begin
    CompLex:=Toprel;
    lexema:=car;
    control:=control+1;
    LeerCar(Fuente,Control,car);
    if (car='=') or (car='>') then
      lexema:=lexema+car
    else control:=control-1;
  end;
  '>':begin
    CompLex:=Toprel;
    lexema:=car;
    control:=control+1;
    LeerCar(Fuente,Control,car);
    if car='='then
      lexema:=lexema+car
    else control:=control-1;
  end;
  '&':CompLex:=Tampersand;
  '(':CompLex:=Tabreparentesis;
  ')':CompLex:=Tcierraparentesis;
  '[':CompLex:=Tabrecorchete;
  ']':CompLex:=Tcierracorchete;
  '{':CompLex:=Tabrellave;
  '}':CompLex:=Tcierrallave;
  else EsSimboloEspecial:=False;
  end;
  if (EsSimboloEspecial and (Length(lexema)=0)) then
    lexema:=car;
  Control:=Control+1;
end;

Procedure ObtenerSiguienteCompLex(Var Fuente:FileOfChar;Var Control:Longint; Var CompLex:TipoSimboloGramatical;Var Lexema:String;Var TS:TablaDeSimbolos);
var
  car:char;
  i:word;
begin
  LeerCar(Fuente,Control,Car);
  While car in [#1..#32] do
  begin
    control:=control+1;
    LeerCar(Fuente,Control,Car);
  end;
  if car=FinArch then
    complex:=pesos
  else
    If EsIdentificador(Fuente,Control,Lexema) then
    begin
      Complex:=Tid;
      for i:=1 to MaxSim do
        if LowerCase(lexema)=TS.elem[i].Lexema then Complex:=TS.elem[i].Complex
    end
      else
        If EsConstanteReal(Fuente,Control,Lexema) then
          CompLex:=Tcreal
        else
          if EsCadena(Fuente,Control,Lexema) then
            CompLex:= Tconstcad
          else
            If not(EsSimboloEspecial(Fuente,Control,Lexema,CompLex)) then MensajeErrorLexico();
End;
end.


