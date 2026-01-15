unit Evaluador;
interface

uses
  SysUtils, crt, AnalizadorLexico, AnalizadorSintactico;

Const
  MaxVar = 18;
  MaxArreglo = 100;

type
  TMatriz = Record
    Celdas: array[1..MaxArreglo,1..MaxArreglo] of real;
    CantFil: word;
    CantCol: word;
  end;
  TTipo=(Tiporeal, Tipomatriz);
  TElemEstado = Record
    lexemaId: string;
    ValReal: real;
    Tipo: TTipo;
    ValMatriz: TMatriz;
  end;
  TEstado = Record
    Elementos:array[1..MaxVar] of TElemEstado;
    Cant: word;
  end;
  TFila = array[1..MaxArreglo] of real;

Procedure InicializarEst(Var E:TEstado);
procedure EvalPrograma(Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
Procedure EvalDecVar(Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
Procedure EvalCuerpoDecVar(Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
Procedure EvalH(Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
Procedure EvalVariable(Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
Procedure EvalI(Var Arbol:t_arbol_derivacion;Var Estado:TEstado;LexemaID:string);
Procedure EvalMatVar(Var Arbol:t_arbol_derivacion;Var Estado:TEstado;LexemaID:string);
Procedure EvalCuerpo (Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
Procedure EvalJ (Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
Procedure EvalSentencia (Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
Procedure EvalAsignacion(var Arbol: t_arbol_derivacion; var Estado: TEstado);
Procedure EvalK(var Arbol: t_arbol_derivacion; var Estado: TEstado; NombreVar: string);
Procedure EvalEscritura(var Arbol: t_arbol_derivacion; var Estado: TEstado);
Procedure EvalLista(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var cadena:string);
Procedure EvalM(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var cadena:string);
Procedure EvalLectura (Var Arbol:t_arbol_derivacion; Var Estado:TEstado);
Procedure EvalN(Var Arbol:t_arbol_derivacion; Var Fil,Col: word);
Procedure EvalExpNum(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz; Var Tipo:TTipo);
Procedure EvalA(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz;Var Tipo:TTipo);
Procedure EvalExpNum1(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz;Var Tipo:TTipo);
Procedure EvalB(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz;Var Tipo:TTipo);
Procedure EvalExpNum2(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz;Var Tipo:TTipo);
Procedure EvalC(var Arbol:t_arbol_derivacion; var Estado:TEstado; var Real:real;Var Matriz:TMatriz;Var Tipo:TTipo);
Procedure EvalExpNum3(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz;Var Tipo:TTipo);
Procedure EvalD(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real; Var Matriz:TMatriz; LexemaID:string;Var Tipo:TTipo);
Procedure EvalConstMat(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Matriz:TMatriz);
Procedure EvalFilas(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Matriz:TMatriz;Var i:word);
Procedure EvalP(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Matriz:TMatriz;Var i:word);
Procedure EvalElemFila(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Fila:TFila;Var j:word);
Procedure EvalQ(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Fila:TFila;Var j:word);
Procedure EvalFunTam(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real);
Procedure EvalR(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;B:Boolean);
Procedure EvalCondicional(var Arbol: t_arbol_derivacion; var Estado: TEstado);
Procedure EvalS(var Arbol: t_arbol_derivacion; var Estado: TEstado);
Procedure EvalCiclo(var Arbol: t_arbol_derivacion; var Estado: TEstado);
Function EvalCondicion(var Arbol: t_arbol_derivacion; var Estado: TEstado):boolean;
Function EvalF(var Arbol: t_arbol_derivacion; var Estado: TEstado; CondicionAnterior:boolean):boolean;
Function EvalCondicion1(var Arbol: t_arbol_derivacion; var Estado: TEstado):boolean;
Function EvalG(var Arbol: t_arbol_derivacion; var Estado: TEstado; CondicionAnterior:boolean):boolean;
Function EvalCondicion2(var Arbol: t_arbol_derivacion; var Estado: TEstado):boolean;
Function EvalCondicion3(var Arbol: t_arbol_derivacion; var Estado: TEstado):boolean;
Procedure Eval(var Raiz: t_arbol_derivacion);

implementation

Procedure MensajeError(Mensaje: string);
begin
  TextColor(red);
  Writeln('ERROR: ',Mensaje);
  readkey;
  Halt;
end;

Procedure InicializarEst(Var E:TEstado);
begin
  E.Cant:=0;
end;

Procedure RecorrerEstado(Var E:TEstado; NombreVar:string; var i:word);
begin
  i:= 1;
  While (E.Elementos[i].lexemaId <> NombreVar) and (i <= E.Cant) do
    inc(i);
  if i > E.Cant then
    MensajeError(Concat('No se encontro la variable <',NombreVar,'>'));
end;

Function ValorDe(Var E:TEstado; NombreVar:string; Fil,Col:Word):real;
Var i:word;
begin
  RecorrerEstado(E,NombreVar,i);
  If Fil=0 then
    ValorDe:= E.Elementos[i].ValReal
  else
    If (Fil<=E.Elementos[i].ValMatriz.CantFil) and (Col<=E.Elementos[i].ValMatriz.CantCol) then
    ValorDe:= E.Elementos[i].ValMatriz.Celdas[Fil,Col]
    else MensajeError('Se intento acceder a una celda inexistente');
end;

Function FilDe(Var E:TEstado; NombreVar:string):word;
Var i:word;
begin
  RecorrerEstado(E,NombreVar,i);
  If E.Elementos[i].Tipo = Tipomatriz then
    FilDe:=E.Elementos[i].ValMatriz.CantFil
  else MensajeError('Los tipos no coinciden');
  end;

Function ColDe(Var E:TEstado; NombreVar:string):word;
Var i:word;
begin
  RecorrerEstado(E,NombreVar,i);
  If E.Elementos[i].Tipo = Tipomatriz then
    ColDe:=E.Elementos[i].ValMatriz.CantCol
  else MensajeError('Los tipos no coinciden');
end;

Function TipoDe(Var E:TEstado; NombreVar:string):TTipo;
Var i:word;
begin
  RecorrerEstado(E,NombreVar,i);
  TipoDe:=E.Elementos[i].Tipo;
end;

Function MatrizDe(Var E:TEstado; NombreVar:string):TMatriz;
Var i,j,l:word;
begin
  MatrizDe.CantFil:=0;
  MatrizDe.CantCol:=0;
  RecorrerEstado(E,NombreVar,i);
  If E.Elementos[i].Tipo = Tipomatriz then
  begin
    for j:=1 to E.Elementos[i].ValMatriz.CantFil do
      for l:=1 to E.Elementos[i].ValMatriz.CantCol do
        MatrizDe.Celdas[j,l]:=E.Elementos[i].ValMatriz.Celdas[j,l];
    MatrizDe.CantFil:=E.Elementos[i].ValMatriz.CantFil;
    MatrizDe.CantCol:=E.Elementos[i].ValMatriz.CantCol;
  end
  else MensajeError('Los tipos no coinciden');
end;

Procedure AgregarVarReal(Var E:TEstado;lexemaid:string;tipo:TTipo);
begin
  if E.Cant<MaxVar then
  begin
    E.Elementos[E.Cant+1].lexemaId:=lexemaid;
    E.Elementos[E.Cant+1].Tipo:=tipo;
    Inc(E.Cant);
  end
  else MensajeError('Se alcanzo el numero maximo de variables');
end;

Procedure AgregarVarMatriz(Var E:TEstado;lexemaid:string;tipo:TTipo;Fil,Col:word);
begin
  if E.Cant<MaxVar then
  begin
    E.Elementos[E.Cant+1].lexemaId:=lexemaid;
    E.Elementos[E.Cant+1].Tipo:=tipo;
    E.Elementos[E.Cant+1].ValMatriz.CantFil:=Fil;
    E.Elementos[E.Cant+1].ValMatriz.CantCol:=Col;
    Inc(E.Cant);
  end
  else MensajeError('Se alcanzo el numero maximo de variables');
end;

Procedure AsignarReal(var E:TEstado; NombreVar:string; Resultado: real);
Var i:word;
begin
  RecorrerEstado(E,NombreVar,i);
  if E.Elementos[i].Tipo = Tiporeal then
    E.Elementos[i].ValReal:= Resultado
  else MensajeError('Los tipos no coinciden');
end;

Procedure AsignarCeldaMat(var E:TEstado; NombreVar:string; Fil,Col: word; Resultado: real);
Var i:word;
begin
  RecorrerEstado(E,NombreVar,i);
  If E.Elementos[i].Tipo = Tipomatriz then
  begin
    If (E.Elementos[i].ValMatriz.CantFil >= Fil) and (E.Elementos[i].ValMatriz.CantCol >= Col) then
      E.Elementos[i].ValMatriz.Celdas[Fil,Col]:= Resultado
    else MensajeError('Se intento acceder a una celda inexistente');
  end
  else MensajeError('Los tipos no coinciden');
end;

Function SacarComillas(cadena:string):string;
begin
  SacarComillas := Copy(cadena, 2, Length(cadena) - 2);
end;

Procedure Mostrar_Mat(Var Matriz:TMatriz);
var
  i,j:word;
begin
  For i:=1 to Matriz.CantFil do
  begin
    writeln(' ');
    For j:=1 to Matriz.CantCol do
    begin
      write(Matriz.Celdas[i,j]:10:4);
    end;
  end;
end;

Function MatToStr(Matriz:TMatriz): string;
var i,j: word;
begin
  if Matriz.CantFil > 1 then MatToStr:= '[['
  else MatToStr:= '[';
  For i:= 1 to Matriz.CantFil do
  begin
    if i <> 1 then
      MatToStr:= MatToStr + ']&[';
    For j:= 1 to Matriz.CantCol do
      if j <> Matriz.CantCol then MatToStr:= MatToStr + FloatToStr(Matriz.Celdas[i,j]) + ';'
      else MatToStr:= MatToStr + FloatToStr(Matriz.Celdas[i,j]);
  end;
  if Matriz.CantFil = 1 then MatToStr:= MatToStr + ']'
  else MatToStr:= MatToStr + ']]';
end;

Function Sumar_Mat(Mat1,Mat2:TMatriz): TMatriz;
Var
  i,j:word;
begin
  if (mat1.CantFil=mat2.CantFil) and (mat1.CantCol=mat2.CantCol) then
  begin
    For i:=1 to mat1.CantFil do
      For j:=1 to mat1.CantCol do
        Sumar_Mat.Celdas[i,j]:=mat1.Celdas[i,j]+mat2.Celdas[i,j];
  Sumar_Mat.CantFil:=mat1.CantFil;
  Sumar_Mat.CantCol:=mat1.CantCol;
  end
  else MensajeError(Utf8ToAnsi('Los tamaños de las matrices a sumar no son validos'));
end;

Function Restar_Mat(Mat1,Mat2:TMatriz):TMatriz;
Var
  i,j:word;
begin
  if (mat1.CantFil=mat2.CantFil) and (mat1.CantCol=mat2.CantCol) then
  begin
    For i:=1 to mat1.CantFil do
      For j:=1 to mat1.CantCol do
        Restar_Mat.Celdas[i,j]:=mat1.Celdas[i,j]-mat2.Celdas[i,j];
  Restar_Mat.CantFil:=mat1.CantFil;
  Restar_Mat.CantCol:=mat1.CantCol;
  end
  else MensajeError(Utf8ToAnsi('Los tamaños de las matrices a restar no son validos'));
end;

Function Multiplicar_Mat(mat1,mat2: TMatriz):TMatriz;
var i,j,k: word;
begin
   If mat1.CantCol = mat2.CantFil then
   begin
     For i:= 1 to mat2.CantCol do
         For j:= 1 to mat1.CantFil do
             For k:= 1 to mat1.CantCol do
                 Multiplicar_Mat.Celdas[j,i]:= Multiplicar_Mat.Celdas[j,i] + mat1.Celdas[j,k]*mat2.Celdas[k,i];
   Multiplicar_Mat.CantFil:= j;
   Multiplicar_Mat.CantCol:= i;
   end
  else MensajeError(Utf8ToAnsi('Los tamaños de las matrices a multiplicar no son validos'));
end;

Function Trasponer(var mat: TMatriz): TMatriz;
var
  i, j: word;
begin
  for i:= 1 to mat.CantCol do
    for j:= 1 to mat.CantFil do
      Result.Celdas[i, j] := mat.Celdas[j, i];
  Result.CantFil:=mat.CantCol;
  Result.CantCol:=mat.CantFil;
end;

Function Multiplicacion_Esc(var mat: TMatriz; escalar: Real): TMatriz;
var
  i, j: integer;
begin
  for i := 1 to mat.CantFil  do
    for j := 1 to mat.CantCol  do
      Result.celdas[i, j]:= escalar * mat.celdas[i, j];
  Result.CantFil:= mat.CantFil;
  Result.CantCol:= mat.CantCol;
end;

//<Program> ::= “Programa” “id” “;” <DecVar> “{“ <Cuerpo> “}” “.”
procedure EvalPrograma(Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
begin
  EvalDecVar(Arbol^.Hijos[4],Estado);
  EvalCuerpo(Arbol^.Hijos[6],Estado);
end;

//<DecVar> ::= “Sea” <CuerpoDecVar> | “ε”
Procedure EvalDecVar(Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
begin
  if Arbol^.cant<>0 then EvalCuerpoDecVar(Arbol^.Hijos[2],Estado);
end;

//<CuerpoDecVar> ::= <Variable> “;” <H>
Procedure EvalCuerpoDecVar(Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
begin
  EvalVariable(Arbol^.Hijos[1],Estado);
  EvalH(Arbol^.Hijos[3],Estado);
end;

//<H> ::= <CuerpoDecVar> | “ε”
Procedure EvalH(Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
begin
  if Arbol^.cant<>0 then EvalCuerpoDecVar(Arbol^.Hijos[1],Estado);
end;

//<Variable> ::= “id” “:” <I>
Procedure EvalVariable(Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
begin
  EvalI(Arbol^.Hijos[3],Estado,Arbol^.Hijos[1]^.Lexema);
end;

//<I> ::= “Real” | <MatVar>
Procedure EvalI(Var Arbol:t_arbol_derivacion;Var Estado:TEstado;LexemaID:string);
begin
  if Arbol^.Hijos[1]^.Simbolo=Treal then
    AgregarVarReal(Estado,LexemaID,Tiporeal)
  else
    EvalMatVar(Arbol^.Hijos[1],Estado,LexemaID)
end;

//<MatVar> ::= “[“ “ConstReal” “&” “ConstReal” “]”
Procedure EvalMatVar(Var Arbol:t_arbol_derivacion;Var Estado:TEstado;LexemaID:string);
var
  Fil,Col:Word;
begin
  Fil:= StrToInt(Arbol^.Hijos[2]^.Lexema);
  Col:= StrToInt(Arbol^.Hijos[4]^.Lexema);
  If (Fil<=MaxArreglo) and (Col<=MaxArreglo) then
    AgregarVarMatriz(Estado,LexemaID,Tipomatriz,Fil,Col)
  else MensajeError('Se exedio el tamanio maximo para las matrices');
end;

//<Cuerpo> ::=  <Sentencia> “;” <J>
Procedure EvalCuerpo (Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
begin
  EvalSentencia(Arbol^.Hijos[1],Estado);
  EvalJ(Arbol^.Hijos[3],Estado)
end;

//<J> ::= <Cuerpo> | “ε”
Procedure EvalJ (Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
begin
  if Arbol^.cant<>0 then EvalCuerpo(Arbol^.Hijos[1],Estado);
end;

//<Sentencia> ::= <Asignación> | <Escritura> | <Lectura> | <Condicional> | <Ciclo>
Procedure EvalSentencia (Var Arbol:t_arbol_derivacion;Var Estado:TEstado);
begin
  Case Arbol^.Hijos[1]^.Simbolo of
    Vasignacion: EvalAsignacion(Arbol^.Hijos[1],Estado);
    Vescritura:EvalEscritura(Arbol^.Hijos[1],Estado);
    Vlectura:EvalLectura(Arbol^.Hijos[1],Estado);
    Vcondicional:EvalCondicional(Arbol^.Hijos[1],Estado);
    Vciclo:EvalCiclo(Arbol^.Hijos[1],Estado);
  end;
end;

//<Asignación> ::= “id” <K>
Procedure EvalAsignacion(var Arbol:t_arbol_derivacion; var Estado:TEstado);
Begin
  EvalK(Arbol^.Hijos[2],Estado,Arbol^.Hijos[1]^.Lexema);
end;

//<K> ::= “:=” <ExpNum> | “[“ <ExpNum>  “&” <ExpNum> “]” “:=” <ExpNum>
Procedure EvalK(var Arbol: t_arbol_derivacion; var Estado:TEstado; NombreVar:string);
Var
  Resultado,FilReal,ColReal: real;
  Fil,Col: Integer;
  Matriz:TMatriz;
  Tipo:TTipo;
Begin
  Case Arbol^.Hijos[1]^.Simbolo of
    Tasig: Begin
      EvalExpNum(Arbol^.hijos[2],Estado,Resultado,Matriz,Tipo);
      if Tipo=Tipomatriz then
      begin
        if (Matriz.CantFil=FilDe(Estado,NombreVar)) and (Matriz.CantCol=ColDe(Estado,NombreVar)) then
        begin
          for Fil:=1 to FilDe(Estado,NombreVar) do
            for Col:=1 to ColDe(Estado,NombreVar) do
              AsignarCeldaMat(Estado,NombreVar,Fil,Col,Matriz.Celdas[Fil,Col]);
        end
        else MensajeError(Utf8ToAnsi('Los tamaños de las matrices no coinciden'));
      end
      else AsignarReal(Estado,NombreVar,Resultado);
    end;
    Tabrecorchete: Begin
      EvalExpNum(Arbol^.hijos[2],Estado,FilReal,Matriz,Tipo);
      if tipo=tiporeal then
      begin
        Fil:= Trunc(FilReal);
        EvalExpNum(Arbol^.hijos[4],Estado,ColReal,Matriz,Tipo);
        if tipo=tiporeal then
        begin
          Col:= Trunc(ColReal);
          EvalExpNum(Arbol^.hijos[7],Estado,Resultado,Matriz,Tipo);
          if tipo=tiporeal then
            AsignarCeldaMat(Estado,NombreVar,Fil,Col,Resultado)
          else MensajeError('Los tipos no coinciden');
        end
        else MensajeError('Los tipos no coinciden');
      end
      else MensajeError('Los tipos no coinciden');
    end;
  end;
end;

//<Escritura> ::= “Imprimir”  “(“ <Lista> ”)”
Procedure EvalEscritura(var Arbol: t_arbol_derivacion; var Estado: TEstado);
var
  cadena:string;
begin
  cadena:='';
  EvalLista(Arbol^.hijos[3],Estado,cadena);
  writeln(cadena);
end;

//<Lista> ::= <ExpNum> <M> | “ConstCad” <M>
Procedure EvalLista(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var cadena:string);
var
  aux:real;
  Matriz:TMatriz;
  Tipo:TTipo;
begin
  EvalM(Arbol^.Hijos[2],Estado,cadena);
  Case Arbol^.Hijos[1]^.Simbolo of
    Tconstcad: begin
      cadena:= Concat(SacarComillas(Arbol^.Hijos[1]^.Lexema),cadena);
    end;
    Vexpnum: begin
      EvalExpNum(Arbol^.Hijos[1],Estado,aux,Matriz,Tipo);
      If Tipo=Tiporeal then
        cadena:=Concat(FloatToStr(aux),cadena)
      else
       cadena:=Concat(MatToStr(Matriz),cadena)
      end;
  end;
end;

//<M> ::= “,” <Lista> | “ε”
Procedure EvalM(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var cadena:string);
begin
  if Arbol^.cant<>0 then
    EvalLista(Arbol^.Hijos[2],Estado,cadena)
  else cadena:='';
end;

//<Lectura> ::= “Entrada” “(“ “ConstCad” “,” “id” <N>
Procedure EvalLectura (Var Arbol:t_arbol_derivacion; Var Estado:TEstado);
Var Entrada: string; Valor: real; Fil,Col: word; Code: shortint;
begin
  Write(SacarComillas(Arbol^.Hijos[3]^.Lexema), ' ');
  readln(Entrada);
  Val(Entrada,Valor,Code);
  If Code = 0 then
    EvalN(Arbol^.Hijos[6],Fil,Col)
  else
    MensajeError('La cadena ingresada no es un valor real');
  If fil=0 then
    AsignarReal(Estado,Arbol^.Hijos[5]^.Lexema,Valor)
  else
    AsignarCeldaMat(Estado,Arbol^.Hijos[5]^.Lexema,Fil,Col,Valor);
end;

//<N> ::= “[“ “ConstReal” “&” “ConstReal” “]” “)” | “)”
Procedure EvalN(Var Arbol:t_arbol_derivacion; Var Fil,Col: word);
begin
  Case Arbol^.Hijos[1]^.Simbolo of
    Tabrecorchete: begin
      Fil:= StrToInt(Arbol^.Hijos[2]^.Lexema);
      Col:= StrToInt(Arbol^.Hijos[4]^.Lexema);
    end;
    Tcierraparentesis: begin
      Fil:= 0;
    end;
  end;
end;

//<ExpNum> ::= <ExpNum1> <A>
Procedure EvalExpNum(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz; Var Tipo:TTipo);
begin
  EvalExpNum1(Arbol^.hijos[1],Estado,Real,Matriz,Tipo);
  EvalA(Arbol^.hijos[2],Estado,Real,Matriz,Tipo);
end;

//<A> ::= “+” <ExpNum1> <A> | “-” <ExpNum1> <A> | “+#” <ExpNum1> <A> | “-#” <ExpNum1> <A> | “ε”
Procedure EvalA(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz; Var Tipo:TTipo);
Var aux: real;
  MatrizAux:TMatriz;
  TipoAux:TTipo;
begin
  if Arbol^.cant<>0 then
  begin
    Case Arbol^.Hijos[1]^.Simbolo of
      Tsuma: begin
        EvalExpNum1(Arbol^.hijos[2],Estado,aux,Matriz,TipoAux);
        if (Tipo=tiporeal) and (TipoAux=tiporeal) then
        begin
          Real:= Real + aux;
          EvalA(Arbol^.hijos[3],Estado,Real,Matriz,Tipo);
        end
        else MensajeError('Los tipos no coinciden');
      end;
      Tresta: begin
        EvalExpNum1(Arbol^.hijos[2],Estado,aux,Matriz,TipoAux);
        if (Tipo=tiporeal) and (TipoAux=tiporeal) then
        begin
          Real:= Real - aux;
          EvalA(Arbol^.hijos[3],Estado,Real,Matriz,Tipo);
        end
        else MensajeError('Los tipos no coinciden');
      end;
      Tsumamat: begin
        EvalExpNum1(Arbol^.hijos[2],Estado,Real,MatrizAux,TipoAux);
        if (Tipo=tipomatriz) and (TipoAux=tipomatriz) then
        begin
          Matriz:=Sumar_Mat(Matriz,MatrizAux);
          EvalA(Arbol^.hijos[3],Estado,Real,Matriz,Tipo);
        end
        else MensajeError('Los tipos no coinciden');
      end;
      Trestamat: begin
        EvalExpNum1(Arbol^.hijos[2],Estado,Real,MatrizAux,TipoAux);
        if (Tipo=tipomatriz) and (TipoAux=tipomatriz) then
        begin
          Matriz:=Restar_Mat(Matriz,MatrizAux);
          EvalA(Arbol^.hijos[3],Estado,Real,Matriz,Tipo);
        end
        else MensajeError('Los tipos no coinciden');
      end;
    end;
  end;
end;

//<ExpNum1> ::= <ExpNum2> <B>
Procedure EvalExpNum1(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz; Var Tipo:TTipo);
begin
  EvalExpNum2(Arbol^.hijos[1],Estado,Real,Matriz,Tipo);
  EvalB(Arbol^.hijos[2],Estado,Real,Matriz,Tipo);
end;

//<B> ::= “*” <ExpNum2> <B> | “/” <ExpNum2> <B> | “*#” <ExpNum2> <B> |  “ε”
Procedure EvalB(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz; Var Tipo:TTipo);
Var aux: real;
  MatrizAux:TMatriz;
  TipoAux:TTipo;
begin
  if Arbol^.cant<>0 then
  begin
    Case Arbol^.Hijos[1]^.Simbolo of
      Tmultiplicacion: begin
        EvalExpNum2(Arbol^.hijos[2],Estado,aux,MatrizAux,TipoAux);
        if (Tipo=tiporeal) and (TipoAux=tiporeal) then
        begin
          Real:= Real * aux;
          EvalB(Arbol^.hijos[3],Estado,Real,Matriz,Tipo);
        end
        else
          if (Tipo=tiporeal) and (TipoAux=tipomatriz) then
          begin
            Matriz:= Multiplicacion_Esc(Matrizaux,Real);
            Tipo:= Tipomatriz;
            EvalB(Arbol^.hijos[3],Estado,Real,Matrizaux,Tipo);
          end
          else
            if (Tipo=tipomatriz) and (TipoAux=tiporeal) then
            begin
              Matriz:= Multiplicacion_Esc(Matriz,aux);
              EvalB(Arbol^.hijos[3],Estado,Real,Matriz,Tipo);
            end
            else MensajeError('Los tipos no coinciden');
      end;
      Tdivision: begin
        EvalExpNum2(Arbol^.hijos[2],Estado,aux,MatrizAux,TipoAux);
        if (Tipo=tiporeal) and (TipoAux=tiporeal) then
        begin
          If aux<>0 then
            Real:= Real/aux
          else MensajeError('Se intento dividir por 0');
            EvalB(Arbol^.hijos[3],Estado,Real,Matriz,Tipo);
        end
        else MensajeError('Los tipos no coinciden');
      end;
      Tmultiplicacionmat: begin
        EvalExpNum2(Arbol^.hijos[2],Estado,aux,MatrizAux,TipoAux);
        if (Tipo=tipomatriz) and (TipoAux=tipomatriz) then
        begin
          Matriz:= Multiplicar_Mat(Matriz,MatrizAux);
          EvalB(Arbol^.hijos[3],Estado,Real,Matriz,Tipo);
        end
        else MensajeError('Los tipos no coinciden');
      end;
    end;
  end;
end;

//<ExpNum2> ::= “Trasponer” “(“ <ExpNum> “)” <C>| <ExpNum3> <C>
Procedure EvalExpNum2(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz; Var Tipo:TTipo);
begin
  if Arbol^.Hijos[1]^.Simbolo = Ttrasponer then
  begin
    EvalExpNum(Arbol^.Hijos[3],Estado,Real,Matriz,Tipo);
    if Tipo=tipomatriz then
    begin
     Matriz:= Trasponer(matriz);
     EvalC(Arbol^.Hijos[5],Estado,Real,Matriz,Tipo);
    end
    else MensajeError('Los tipos no coinciden');
  end
  else
  begin
    EvalExpNum3(Arbol^.Hijos[1],Estado,Real,Matriz,Tipo);
    EvalC(Arbol^.Hijos[2],Estado,Real,Matriz,Tipo);
  end;
end;

//<C> ::= “^” <ExpNum3> <C> | “ε”
Procedure EvalC(var Arbol:t_arbol_derivacion; var Estado:TEstado; var Real:real;Var Matriz:TMatriz; Var Tipo:TTipo);
Var aux: real;
  MatrizAux:TMatriz;
  TipoAux:TTipo;
begin
  If Arbol^.Cant<>0 then
  begin
    EvalExpNum3(Arbol^.Hijos[2],Estado,aux,MatrizAux,TipoAux);
    if (tipo=tiporeal) and (TipoAux=tiporeal) then
    begin
      Real:= Exp(aux*Ln(Real));
      EvalC(Arbol^.Hijos[3],Estado,Real,Matriz,Tipo);
    end
    else MensajeError('Los tipos no coinciden');
  end;
end;

//<ExpNum3> ::= “id” <D> | “ConstReal” | “(“ <ExpNum> “)” | <FunTam> | “-” <ExpNum3> | <ConstMat>
Procedure EvalExpNum3(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real;Var Matriz:TMatriz;Var Tipo:TTipo);
begin
  Case Arbol^.Hijos[1]^.Simbolo of
    Tid: begin
      EvalD(Arbol^.Hijos[2],Estado,Real,Matriz,Arbol^.Hijos[1]^.Lexema,Tipo);
    end;
    Tcreal: begin
      Val(Arbol^.Hijos[1]^.Lexema,Real);
      Tipo:=Tiporeal;
    end;
    Tabreparentesis: EvalExpNum(Arbol^.Hijos[2],Estado,Real,Matriz,Tipo);
    Vfuntam:begin
      EvalFunTam(Arbol^.Hijos[1],Estado,Real);
      Tipo:=tiporeal;
    end;
    Tresta: begin
      EvalExpNum3(Arbol^.Hijos[2],Estado,Real,Matriz,Tipo);
      if Tipo=Tiporeal then
        Real:= -Real
      else MensajeError('Los tipos no coinciden');
    end;
    Vconstmat:begin
      EvalConstMat(Arbol^.Hijos[1],Estado,Matriz);
      tipo:=Tipomatriz;
    end;
  end;
end;

//<D> ::= “[“ <ExpNum> “&” <ExpNum> “]” | “ε”
Procedure EvalD(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real; Var Matriz:TMatriz; LexemaID:string;Var Tipo:TTipo);
var
  tipoaux1,tipoaux2:TTipo;
  a,b:real;
begin
  if Arbol^.Cant <> 0 then
  begin
    EvalExpNum(Arbol^.Hijos[2],Estado,a,Matriz,tipoaux1);
    EvalExpNum(Arbol^.Hijos[4],Estado,b,Matriz,tipoaux2);
    if (tipoaux1=tiporeal) and (tipoaux2=tiporeal)then
    begin
      Real:=ValorDe(Estado,LexemaID,Trunc(a),Trunc(b));
      Tipo:=Tiporeal;
    end
    else MensajeError('Los tipos no coinciden');
  end
  else
  begin
    Tipo:=TipoDe(Estado,LexemaID);
    if Tipo=tiporeal then
      Real:=ValorDe(Estado,LexemaID,0,0)
    else
      Matriz:=MatrizDe(Estado,LexemaID);
  end;
end;

//<ConstMat> ::= “[“ <Filas> “]”
Procedure EvalConstMat(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Matriz:TMatriz);
var
  i:word;
begin
  i:=1;
  Matriz.CantFil:=0;
  Matriz.CantCol:=0;
  EvalFilas(Arbol^.Hijos[2],Estado,Matriz,i);
end;

//<Filas> ::= “[“ <ElemFila> “]” <P>
Procedure EvalFilas(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Matriz:TMatriz;Var i:word);
var
  j,x:word;
  Fila:TFila;
begin
  j:=1;
  EvalElemFila(Arbol^.Hijos[2],Estado,Fila,j);
  if Matriz.CantCol=0 then
    Matriz.CantCol:= j
  else
    if Matriz.CantCol<>j then
      MensajeError('La matriz que se ingreso es inconsistente');
  for x:=1 to j do
    Matriz.Celdas[i,x]:=Fila[x];
  Matriz.CantFil:=Matriz.CantFil+1;
  EvalP(Arbol^.Hijos[4],Estado,Matriz,i);
end;

//<P> ::= “&” <Filas> | “ε”
Procedure EvalP(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Matriz:TMatriz;Var i:word);
begin
  if Arbol^.cant<>0 then
  begin
    i:=i+1;
    EvalFilas(Arbol^.Hijos[2],Estado,Matriz,i);
  end;
end;

//<ElemFila> ::= <ExpNum> <Q>
Procedure EvalElemFila(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Fila:TFila;Var j:word);
var
  aux:real;
  Mat:TMatriz;
  Tipo:TTipo;
begin
  EvalExpNum(Arbol^.Hijos[1],Estado,aux,Mat,Tipo);
  if tipo=tiporeal then
    Fila[j]:=aux
  else MensajeError('Los tipos no coinciden');
  EvalQ(Arbol^.Hijos[2],Estado,Fila,j);
end;

//<Q> ::= “,” <ElemFila> | “ε”
Procedure EvalQ(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Fila:TFila;Var j:word);
begin
  if Arbol^.cant<>0 then
  begin
    j:=j+1;
    EvalElemFila(Arbol^.Hijos[2],Estado,Fila,j);
  end;
end;

//<FunTam> ::= “Fil” “(“ <R> | “Col” “(“ <R>
Procedure EvalFunTam(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real);
Var
  b:boolean;
begin
  case Arbol^.Hijos[1]^.Simbolo of
    Tfil:begin
      b:=True; //Filas --> True
      EvalR(Arbol^.Hijos[3],Estado,Real,b);
    end;
    Tcol:begin
      b:=False; //Columnas --> False
      EvalR(Arbol^.Hijos[3],Estado,Real,b);
    end;
  end;
end;

//<R> ::= “id” “)” | <ConstMat> “)”
Procedure EvalR(var Arbol: t_arbol_derivacion; var Estado: TEstado;Var Real:real; B:Boolean);
var
  Matrizaux:TMatriz;
begin
  case Arbol^.Hijos[1]^.Simbolo of
    Tid: begin
      if B then Real:=FilDe(Estado,Arbol^.Hijos[1]^.Lexema) else Real:=ColDe(Estado,Arbol^.Hijos[1]^.Lexema);
    end;
    Vconstmat: begin
      EvalConstMat(Arbol^.Hijos[1],Estado,Matrizaux);
      if B then Real:=Matrizaux.CantFil else Real:=Matrizaux.CantCol;
    end;
  end;
end;

//<Condicional> ::= “Si” <Condición> “Entonces” “{“ <Cuerpo> “}” <S>
Procedure EvalCondicional(var Arbol: t_arbol_derivacion; var Estado: TEstado);
begin
  if EvalCondicion(Arbol^.hijos[2],Estado) then EvalCuerpo(Arbol^.hijos[5],Estado) else EvalS(Arbol^.hijos[7],Estado);
end;

//<S> ::= “Sino” “{“ <Cuerpo> “}” | “ε”
Procedure EvalS(var Arbol: t_arbol_derivacion; var Estado: TEstado);
begin
  if Arbol^.cant<>0 then EvalCuerpo(Arbol^.hijos[3],Estado);
end;

//<Ciclo> ::= “Mientras” <Condición> “Hacer” “{“ <Cuerpo> “}”
Procedure EvalCiclo(var Arbol: t_arbol_derivacion; var Estado: TEstado);
begin
  while EvalCondicion(Arbol^.hijos[2],Estado) do EvalCuerpo(Arbol^.hijos[5],Estado);
end;

//<Condición> ::= <Condición1> <F>
Function EvalCondicion(var Arbol: t_arbol_derivacion; var Estado: TEstado):boolean;
begin
  EvalCondicion:= EvalF(Arbol^.hijos[2],Estado,EvalCondicion1(Arbol^.hijos[1],Estado));
end;

//<F> ::= “Or” <Condicion1> <F> | “ε”
Function EvalF(var Arbol: t_arbol_derivacion; var Estado: TEstado; CondicionAnterior:boolean):boolean;
begin
  if Arbol^.cant<>0 then
  begin
    EvalF:= EvalF(Arbol^.hijos[3],Estado,(CondicionAnterior Or EvalCondicion1(Arbol^.hijos[2],Estado)));
  end else EvalF:= CondicionAnterior;
end;

//<Condición1> ::= <Condición2> <G>
Function EvalCondicion1(var Arbol: t_arbol_derivacion; var Estado: TEstado):boolean;
begin
  EvalCondicion1:=EvalG(Arbol^.hijos[2],Estado,EvalCondicion2(Arbol^.hijos[1],Estado));
end;

//<G> ::= “And” <Condicion2> <G> | “ε”
Function EvalG(var Arbol: t_arbol_derivacion; var Estado: TEstado; CondicionAnterior:boolean):boolean;
begin
  if Arbol^.cant<>0 then
  begin
    EvalG:= EvalG(Arbol^.hijos[3],Estado,(CondicionAnterior And EvalCondicion2(Arbol^.hijos[2],Estado)));
  end else EvalG:= CondicionAnterior;
end;

//<Condición2> ::= “Not” “(“ <Condición> “)” | <Condición3>
Function EvalCondicion2(var Arbol: t_arbol_derivacion; var Estado: TEstado):boolean;
begin
  if Arbol^.hijos[1]^.Simbolo=Tnot then
  begin
    EvalCondicion2:= (Not EvalCondicion(Arbol^.hijos[3],Estado));
  end else EvalCondicion2:= EvalCondicion3(Arbol^.hijos[1],Estado);

end;

//<Condición3> ::= <ExpNum> “OpRel” <ExpNum>
Function EvalCondicion3(var Arbol: t_arbol_derivacion; var Estado: TEstado):boolean;
var
  a,b:real;
  Matriz:TMatriz;
  Tipoa,Tipob:TTipo;
begin
  Tipoa:=tiporeal;
  Tipob:=tiporeal;
  Matriz.CantFil:=0;
  Matriz.CantCol:=0;
  a:=0;
  b:=0;
  EvalExpNum(Arbol^.hijos[1],Estado,a,Matriz,Tipoa);
  EvalExpNum(Arbol^.hijos[3],Estado,b,Matriz,Tipob);
  If (Tipoa=tiporeal) and (Tipob=tiporeal) then
  case Arbol^.hijos[2]^.Lexema of
    '<': EvalCondicion3:= a < b;
    '>': EvalCondicion3:=a > b;
    '=': EvalCondicion3:= a = b;
    '<>': EvalCondicion3:= a <> b;
    '<=': EvalCondicion3:= a <= b;
    '>=': EvalCondicion3:= a >= b;
  end
  else MensajeError('Los tipos no coinciden');
end;

Procedure Eval(var Raiz: t_arbol_derivacion);
Var
  Estado: TEstado;
begin
  InicializarEst(Estado);
  EvalPrograma(Raiz,Estado);
end;

end.

