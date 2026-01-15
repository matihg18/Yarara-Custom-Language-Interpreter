unit TAS;

{$codepage utf8}

interface

uses
  crt, ManejoArchivo, AnalizadorLexico, AnalizadorSintactico;

Const
  FilasTAS = 42;
  ColumnasTAS = 42;

type
  t_matriz = array of array of string;
  t_vecsimg = array of TipoSimboloGramatical;

procedure ImprimirTAS(tas: tipo_TAS);
Procedure CrearTAS(Var TAS: tipo_TAS);

implementation

procedure InicializarMatriz(var matriz: t_matriz; filas, columnas: word);
begin
  SetLength(matriz, filas, columnas);
end;

procedure Pasar(var archivo: Texto; var matriz: t_matriz);
var
  linea, palabra: string;
  i, j, k: Integer;
begin
  k := 0;
  while not EOF(archivo) do
  begin
    ReadLn(archivo, linea);
    i := 0;
    palabra := '';
    for j := 1 to Length(linea) do
    begin
      if linea[j] <> ',' then
        palabra := palabra + linea[j]
      else
      begin
        if i < Length(matriz[0]) then
        begin
          matriz[k, i] := palabra;
          Inc(i);
        end;
        palabra := '';
      end;
    end;
    if i < Length(matriz[0]) then
      matriz[k, i] := palabra;
    Inc(k);
  end;
end;

function StringToTipoSimboloGramatical(s: string): TipoSimboloGramatical;
begin
  case s of
    '?Programa?': Result := Tprograma;
    '?id?': Result := Tid;
    '?;?': Result := Tpycom;
    '?{?': Result := Tabrellave;
    '?}?': Result := Tcierrallave;
    '?.?': Result := Tpunto;
    '?Sea?': Result := Tsea;
    '?:?': Result := Tdospuntos;
    '?Real?': Result := Treal;
    '?[?': Result := Tabrecorchete;
    '?ConstReal?': Result := Tcreal;
    '?&?': Result := Tampersand;
    '?]?': Result := Tcierracorchete;
    '?:=?': Result := Tasig;
    '?Imprimir?': Result := Timprimir;
    '?(?': Result := Tabreparentesis;
    '?)?': Result := Tcierraparentesis;
    '?ConstCad?': Result := Tconstcad;
    '?c?': Result := Tcoma;
    '?Entrada?': Result := Tentrada;
    '?+?': Result := Tsuma;
    '?-?': Result := Tresta;
    '?+#?': Result := Tsumamat;
    '?-#?': Result := Trestamat;
    '?*?': Result := Tmultiplicacion;
    '?/?': Result := Tdivision;
    '?*#?': Result := Tmultiplicacionmat;
    '?Trasponer?': Result := Ttrasponer;
    '?^?': Result := Tpotencia;
    '?Fil?': Result := Tfil;
    '?Col?': Result := Tcol;
    '?Si?': Result := Tsi;
    '?Entonces?': Result := Tentonces;
    '?Sino?': Result := Tsino;
    '?Mientras?': Result := Tmientras;
    '?Hacer?': Result := Thacer;
    '?Or?': Result := Tor;
    '?And?': Result := Tand;
    '?Not?': Result := Tnot;
    '?OpRel?': Result := Toprel;
    '?$?': Result := pesos;
    '<Program>': Result := Vprogram;
    '<DecVar>': Result := Vdecvar;
    '<CuerpoDecVar>': Result := Vcuerpodecvar;
    '<Variable>': Result := Vvariable;
    '<MatVar>': Result := Vmatvar;
    '<Cuerpo>': Result := Vcuerpo;
    '<Sentencia>': Result := Vsentencia;
    '<Asignacion>': Result := Vasignacion;
    '<Escritura>': Result := Vescritura;
    '<Lista>': Result := Vlista;
    '<Lectura>': Result := Vlectura;
    '<Condicional>': Result := Vcondicional;
    '<Ciclo>': Result := Vciclo;
    '<ExpNum>': Result := Vexpnum;
    '<ExpNum1>': Result := Vexpnum1;
    '<ExpNum2>': Result := Vexpnum2;
    '<ExpNum3>': Result := Vexpnum3;
    '<ConstMat>': Result := Vconstmat;
    '<Filas>': Result := Vfilas;
    '<ElemFila>': Result := Velemfila;
    '<FunTam>': Result := Vfuntam;
    '<Condicion>': Result := Vcondicion;
    '<Condicion1>': Result := Vcondicion1;
    '<Condicion2>': Result := Vcondicion2;
    '<Condicion3>': Result := Vcondicion3;
    '<A>': Result := Va;
    '<B>': Result := Vb;
    '<C>': Result := Vc;
    '<D>': Result := Vd;
    '<F>': Result := Vf;
    '<G>': Result := Vg;
    '<H>': Result := Vh;
    '<I>': Result := Vi;
    '<J>': Result := Vj;
    '<K>': Result := Vk;
    '<M>': Result := Vm;
    '<N>': Result := Vn;
    '<P>': Result := Vp;
    '<Q>': Result := Vq;
    '<R>': Result := Vr;
    '<S>': Result := Vs;
  else
    Result := error;
  end;
end;

procedure DividirEnPalabras(str: string; var vector: t_vecsimg);
var
  i, k, len: Integer;
  aux: string;
  enComillas, enAngulos: Boolean;
begin
  i := 1;
  k := 0;
  len := Length(str);
  enComillas := False;
  enAngulos := False;
  SetLength(vector, 0);
  while i <= len do
  begin
    if str[i] = ' ' then
      inc(i)
    else
    begin
      if (i<=len-2) and (str[i]='?')  then
      begin
        enComillas := not enComillas;
        if enComillas then
        begin
          aux := '?';
          Inc(i,3);
        end
        else
        begin
          aux := aux + '?';
          SetLength(vector, Length(vector) + 1);
          vector[High(vector)] := StringToTipoSimboloGramatical(aux);
          aux := '';
          Inc(i,3);
        end;
      end
      else
        if (str[i] = '<') then
        begin
          enAngulos := True;
          aux := '<';
          Inc(i);
        end
        else
          if (str[i] = '>') and enAngulos then
          begin
            aux := aux + '>';
            enAngulos := False;
            SetLength(vector, Length(vector) + 1);
            vector[High(vector)] := StringToTipoSimboloGramatical(aux);
            aux := '';
            Inc(i);
          end
          else
          begin
            if enComillas or enAngulos then
              aux := aux + str[i];
            Inc(i);
          end;
    end;
  end;
end;

procedure InicializarTAS(var tas: tipo_TAS);
var
  i, j: TipoSimboloGramatical;
begin
  for i := Vprogram to Vs do
    for j := Tprograma to pesos do
      tas[i, j] := nil;
end;

procedure CargarTAS(var tas: tipo_tas; matriz: t_matriz);
var
  i, j, g, k: integer;
  vector: t_vecsimg;
begin
  for j := Ord(Tprograma) to Ord(pesos) do
  begin
    g := 1;
    for i := Ord(Vprogram) to Ord(Vs) do
    begin
      DividirEnPalabras(matriz[g, j+1], vector);
      if length(vector)>0 then
      begin
        New(tas[TipoSimboloGramatical(i), TipoSimboloGramatical(j)]);
        tas[TipoSimboloGramatical(i), TipoSimboloGramatical(j)]^.cant := 0;
        if vector[0]<>error then
        begin
        tas[TipoSimboloGramatical(i), TipoSimboloGramatical(j)]^.cant := Length(vector);
        for k := 1 to Length(vector) do
          tas[TipoSimboloGramatical(i), TipoSimboloGramatical(j)]^.elem[k] := vector[k - 1];
        end;
      end;
      Inc(g);
    end;
  end;
end;

procedure ImprimirTAS(tas: tipo_tas);
var
  i, j :TipoSimboloGramatical;
  k:integer;
begin
  for i := Vprogram to Vs do
  begin
    for  j := Tprograma to pesos do
    begin
      if Assigned(tas[i, j]) then
      begin
        WriteLn('Celda tas[', i, ',', j, ']:');
        WriteLn('Cantidad de elementos:', tas[i, j]^.cant);
        Write('Elementos:');
        for k := 1 to tas[i, j]^.cant do
        begin
          Write(' ', tas[i, j]^.elem[k]);
          readkey;
        end;
        WriteLn;
      end
      else
      begin
        WriteLn('Celda tas[', i, ',', j, '] no está asignada.');
        readkey;
      end;
    end;
  end;
end;

Procedure CrearTAS(Var TAS: tipo_TAS);
Var
  Matriz: t_matriz;
  Archivo: Texto;
Begin
 InicializarMatriz(Matriz, FilasTAS, ColumnasTAS);
 InicializarTAS(TAS);
 AbrirArchivotextRE(Archivo,DirTAS);
 Pasar(Archivo,Matriz);
 CerrarArchivotext(Archivo);
 CargarTAS(TAS,Matriz);
end;
end.

