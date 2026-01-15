unit Interpretador;

interface

uses
  crt, SysUtils, ManejoArchivo, TAS, AnalizadorSintactico, Evaluador;

Procedure Yarara;

implementation

Function ValidaRuta(ruta:string):boolean;
var i, j: word;
begin
  for i:=1 to Length(ruta) do
    if ruta[i] = '\' then
      j:= i;
  Delete(ruta,1,j);
  Result:= (FileExists(ruta));
end;

Procedure PedirRuta(Var ruta:string);
begin
  Repeat
    TextColor(lightblue);
    Write('Ingrese la ruta del archivo a ejecutar: ');
    TextColor(white);
    readln(ruta);
    ClrScr;
  until ValidaRuta(ruta);
end;

Procedure Yarara;
var
  Fuente:FileOfChar;
  ArchArbol:textfile;
  tas1:tipo_tas;
  Raiz:T_arbol_derivacion;
  ruta:string;
begin
  PedirRuta(Ruta);
  AbrirArchivo(Fuente,ruta);
  creartas(tas1);
  //ImprimirTAS(tas1);
  Analizador(Fuente,ArchArbol,Raiz,tas1);
  //Mostrar_Arbol(Raiz);
  CerrarArchivo(Fuente);
  Eval(raiz);
  readkey;
end;
end.

