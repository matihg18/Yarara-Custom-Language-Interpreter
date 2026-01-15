unit AnalizadorSintactico;

interface

uses
  crt, ManejoArchivo, AnalizadorLexico;

const
  MaxPila=100;
  MaxProduccion=10;
  max=10;

type
  t_produccion= record
    elem: array [1..maxProduccion] of TipoSimboloGramatical;
    cant: byte;
  end;
  t_puntero_produccion=  ^t_produccion;
  tipo_TAS= array [Vprogram..Vs,Tprograma..pesos] of t_puntero_produccion;
  t_arbol_derivacion= ^t_nodo_arbol;
  t_nodo_arbol= record
    Simbolo:TipoSimboloGramatical;
    Lexema:string;
    Hijos:array[1..max] of t_arbol_derivacion;
    Cant:byte;
  end;
  t_elem_Pila= record
    simb: TipoSimboloGramatical;
    nodo: t_arbol_derivacion;
  end;
  t_pila= record
    elem: array [1..maxPila] of t_elem_Pila;
    tope: word;
  end;

Procedure Mostrar_arbol(var arbol:t_arbol_derivacion);
Procedure Analizador(var Fuente:FileOfChar;var ArchArbol:textfile; var Raiz:t_arbol_derivacion; TAS:tipo_tas);

implementation

function TipoSimboloGramaticalToStr(ts: TipoSimboloGramatical): string;
begin
  case ts of
    Tprograma: Result := 'Programa';
    Tid: Result := 'Identificador';
    Tpycom: Result := ';';
    Tabrellave: Result := '{';
    Tcierrallave: Result := '}';
    Tpunto: Result := '.';
    Tsea: Result := 'Sea';
    Tdospuntos: Result := ':';
    Treal: Result := 'Real';
    Tabrecorchete: Result := '[';
    Tcreal: Result := 'Constante Real';
    Tampersand: Result := '&';
    Tcierracorchete: Result := ']';
    Tasig: Result := ':=';
    Timprimir: Result := 'Imprimir';
    Tabreparentesis: Result := '(';
    Tcierraparentesis: Result := ')';
    Tconstcad: Result := 'Constante Cadena';
    Tcoma: Result := ',';
    Tentrada: Result := 'Entrada';
    Tsuma: Result := '+';
    Tresta: Result := '-';
    Tsumamat: Result := '+#';
    Trestamat: Result := '-#';
    Tmultiplicacion: Result := '*';
    Tdivision: Result := '/';
    Tmultiplicacionmat: Result := '*#';
    Ttrasponer: Result := 'Trasponer';
    Tpotencia: Result := '^';
    Tfil: Result := 'Fil';
    Tcol: Result := 'Col';
    Tsi: Result := 'Si';
    Tentonces: Result := 'Entonces';
    Tsino: Result := 'Sino';
    Tmientras: Result := 'Mientras';
    Thacer: Result := 'Hacer';
    Tor: Result := 'Or';
    Tand: Result := 'And';
    Tnot: Result := 'Not';
    Toprel: Result := 'Operador Relacional';
  end;
end;

Procedure MensajeErrorSintactico(Esperado,Encontrado:TipoSimboloGramatical);
Begin
  TextColor(red);
  Write('ERROR SINTACTICO');
  TextColor(white);
  if esperado in [Tprograma..Toprel] then
    writeln(': Se esperaba ',TipoSimboloGramaticalToStr(Esperado),' y se encontro ',TipoSimboloGramaticalToStr(Encontrado));
  readkey;
  Halt;
end;

procedure InicializarPila(var P: t_pila);
begin
  P.tope:=0;
end;

Procedure Mostrar_arbol (var arbol:t_arbol_derivacion);
var i:integer;
begin
  writeln(arbol^.simbolo,'-->',arbol^.Lexema) ;
  for i:=1 to arbol^.cant do
    Mostrar_arbol(arbol^.hijos[i]);
end;

procedure guardarArbol(var ar:texto; var raiz:t_arbol_derivacion; Desplazamiento:integer);
var i:integer;
begin
  Writeln(ar, '':desplazamiento,raiz^.simbolo,': ',raiz^.lexema);
  for i:=1 to raiz^.cant do
    guardarArbol(ar,raiz^.hijos[i],Desplazamiento+2);
end;

Procedure Crear_Arbol (Var Raiz:t_arbol_derivacion);
begin
  Raiz:=nil;
end;

procedure Inicializar_Hijos(var raiz:t_arbol_derivacion);
var
  i:byte;
begin
  for i:=1 to max do raiz^.Hijos[i]:=Nil;
end;

Procedure Crear_Nodo (var Raiz:t_arbol_derivacion; CompLex:tiposimbologramatical);
begin
 New(Raiz);
 raiz^.simbolo:=complex;
 raiz^.Lexema:='';
 raiz^.Cant:=0;
 inicializar_hijos(raiz);
end;

Procedure Agregar_Hijo(var Padre:t_arbol_derivacion; var Hijo:t_arbol_derivacion; CompLex:TipoSimboloGramatical; NumHijo: byte);
begin
  Crear_Nodo(Hijo,CompLex);
  Padre^.Hijos[NumHijo]:= Hijo;
  Inc(Padre^.Cant);
end;

procedure Apilar(var Pila:t_pila; elem:t_elem_Pila);
begin
  if Pila.tope<maxPila then
  begin
    Inc(Pila.tope);
    Pila.elem[Pila.tope]:=elem;
  end;
end;

function Desapilar(var Pila:t_pila):t_elem_Pila;
begin
  if Pila.tope > 0 then
  begin
    Desapilar:= Pila.elem[Pila.tope];
    Dec(Pila.tope);
  end;
end;

Procedure IniciarAnalizador(var Pila:t_pila; var Raiz:t_arbol_derivacion);
var
  elemento:T_elem_pila;
  complex:tiposimbologramatical;
begin
  InicializarPila(Pila);
  elemento.simb:=pesos;
  elemento.nodo:=nil;
  Apilar(Pila,elemento);
  Crear_Arbol(Raiz);
  complex:=Vprogram;
  Crear_nodo(Raiz,complex);
  elemento.simb:=Vprogram;
  elemento.nodo:=Raiz;
  Apilar(Pila,elemento);
end;

Procedure Analizador(var Fuente:FileOfChar;var ArchArbol:textfile; var Raiz:t_arbol_derivacion; TAS:tipo_tas);
var
  ComPlex:TipoSimboloGramatical;
  Lexema:String;
  control:longint;
  elemento,aux:t_elem_pila;
  Fail,Exito:boolean;
  i:byte;
  Hijo:t_arbol_derivacion;
  TS:TablaDeSimbolos;
  Pila:t_pila;
begin
  Control:=0;
  Lexema:='';
  Exito:=false;
  Fail:=false;
  Inicializar_TS(TS);
  IniciarAnalizador(Pila,Raiz);
  ObtenerSiguienteCompLex(Fuente,control,CompLex,Lexema,TS);
  While not(Exito or Fail) do
  begin
    Elemento:=Desapilar(Pila);
    if elemento.simb in [Tprograma..Toprel] then
    begin
      if (elemento.simb<>CompLex) then
      begin
        Fail:=True;
        MensajeErrorSintactico(Elemento.simb,CompLex);
      end
      else
      begin
        elemento.nodo^.Lexema:= Lexema;
        ObtenerSiguienteCompLex(Fuente,control,CompLex,Lexema,TS);
      end
    end
    else
      if elemento.simb in [Vprogram..Vs] then
      begin
        if TAS[elemento.simb,CompLex]<>nil then
          for i:=TAS[elemento.simb,Complex]^.cant downto 1 do
          begin
            agregar_hijo(elemento.nodo,hijo,TAS[elemento.simb,complex]^.elem[i],i);
            aux.nodo:=hijo;
            aux.simb:=TAS[elemento.simb,CompLex]^.elem[i];
            Apilar(Pila,aux);
          end
        else
          MensajeErrorSintactico(elemento.simb,ComPlex);
      end
      else
      begin
        if (elemento.simb=pesos) and (complex=pesos) then exito:=true else
        begin
          Fail:=true;
          MensajeErrorSintactico(Elemento.simb,CompLex);
        end;
      end;
  end;
  if exito=true then
  begin
    CrearArchivotext(ArchArbol,DirArbol);
    GuardarArbol(ArchArbol,Raiz,1);
    CerrarArchivotext(ArchArbol);
  end;
end;
end.

