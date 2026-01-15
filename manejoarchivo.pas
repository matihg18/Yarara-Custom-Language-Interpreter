unit ManejoArchivo;

interface

const
   FinArch= #0;
   DirFuente= '.\Codigo.txt';
   DirArbol= '.\arbol.txt';
   DirTAS= '.\tas.txt';

type
  FileOfChar= file of char;
  Texto= Textfile;

Procedure CrearArchivotext(var Fuente:Texto; ruta:string);
Procedure AbrirArchivotextRE(var Fuente:Texto; ruta:string);
Procedure CerrarArchivotext(Var Fuente:Texto);
Procedure AbrirArchivo(var Fuente:FileOfChar;ruta:string);
Procedure CerrarArchivo(Var Fuente:FileOfChar);
procedure LeerCar(var Fuente:FileOfChar;var control:Longint; var car:char);

implementation

Procedure CrearArchivotext(var Fuente:Texto; ruta:string);
begin
  Assign(Fuente,ruta);
  Rewrite(Fuente);
end;

Procedure AbrirArchivotextRE(var Fuente:Texto; ruta:string);
begin
  Assign(Fuente,ruta);
  Reset(Fuente);
end;

Procedure CerrarArchivotext(Var Fuente:Texto);
begin
 Close(Fuente);
end;

Procedure AbrirArchivo(var Fuente:FileOfChar; ruta:string);
begin
  Assign(Fuente,ruta);
  Reset(Fuente);
end;

Procedure CerrarArchivo(Var Fuente:FileOfChar);
begin
 Close(Fuente);
end;

procedure LeerCar(var Fuente:FileOfChar; var control:Longint; var car:char);
begin
  if control < filesize(Fuente) then
  begin
    seek(FUENTE,control);
    read(fuente,car);
  end
  else
    car:=FinArch;
end;
end.

