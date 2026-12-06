unit Day06;
{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes;

function SolvePart1(const InputLines: TStrings): String;
function SolvePart2(const InputLines: TStrings; const IsExample: Boolean = False): String;

implementation

uses
  sysutils, Generics.Collections, RegExpr, Generics.Defaults, Math;

type
  TNavPoint = record
    Cur: String;
    Left: String;
    Right: String;
    Prev: String;
    class function Create(const ACur: String; const ALeft: String; const ARight: String; const APrev: String): TNavPoint; static;
  end;

  TGridArray = specialize TDictionary<String, TPoint>;
  TCoordinate = TGridArray.TDictionaryPair;
  TCoordinates = array of TCoordinate;

  TGrid = class(specialize TDictionary<String, TStrings>)
  private
    procedure EnsureNode(const Node: String);
    function GetEdges(): TStrings;
    function GetCorners(): TStrings;
  public
    procedure AddPoint(const Node, Point: String);
    procedure Print();
    destructor Destroy; override;
    class function Create(const InputLines: TStrings): TGrid; static;
    function FindCenter(): String;
    function RealizeArray(): TGridArray;
    function FindSide(const Corner: String; const FirstEdge: String): TStrings;
    function MoveIn(const Nav: TNavPoint):  TNavPoint;

    property Edges: TStrings read GetEdges;
    property Corners: TStrings read GetCorners;
  end;

class function TNavPoint.Create(const ACur: String; const ALeft: String; const ARight: String; const APrev: String): TNavPoint;
begin
  Result.Cur := ACur;
  Result.Left := ALeft;
  Result.Right := ARight;
  Result.Prev := APrev;
end;

procedure TGrid.EnsureNode(const Node: String);
begin
  if not ContainsKey(Node) then
    Add(Node, TStringList.Create);
end;

procedure TGrid.AddPoint(const Node, Point: String);
var
  Connections: TStrings;
begin
  EnsureNode(Node);
  EnsureNode(Point);
  Connections := Self[Node];
  if Connections.IndexOf(Point) < 0 then
    Connections.Add(Point);
  if Node <> Point then
  begin
    Connections := Self[Point];
    if Connections.IndexOf(Node) < 0 then
      Connections.Add(Node);
  end;
end;

destructor TGrid.Destroy;
var
  Node: String;
begin
  for Node in Keys do
    Self[Node].Free;
  inherited Destroy;
end;

procedure TGrid.Print();
var
  Node: String;
  Line: String;
  i: Integer;
  Connections: TStrings;
  Separator: string;
begin
  for Node in Self.Keys do
  begin
    Line := Node+'->';
    Separator := '';
    Connections := Self[Node];
    for i := 0 to Connections.Count-1 do
    begin
      Line := Line + Separator + Connections[i];
      Separator := ', ';
    end;
    Writeln(Line);
    //WriteLn(Node, ' -> ', Grid[Node]);
  end;
end;

class function TGrid.Create(const InputLines: TStrings): TGrid;
var
  Re: TRegExpr;
  Node, Point: String;
  Line: String;
begin
  Re := TRegExpr.Create;
  Re.Expression :=  '([^\s,-]+)';
  Result := TGrid.Create;

  for Line in InputLines do
  begin
    if Re.Exec(Line) then
    begin
      Node := Re.Match[1];
      while Re.ExecNext do
      begin
        Point := Re.Match[1];
        Result.AddPoint(Node, Point);
      end;
    end;
  end;
  //Result.Print();
end;

function TGrid.GetEdges(): TStrings;
var
  Node: String; 
begin
  Result := TStringList.Create;
  for Node in Keys do
    if (Self[Node].Count = 3) then
      Result.Add(Node);
end;

function TGrid.GetCorners(): TStrings;
var 
  Node: String;
begin
  Result := TStringList.Create;
  for Node in Keys do
    if (Self[Node].Count = 2) then
      Result.Add(Node);
end;

function TGrid.FindSide(const Corner: String; const FirstEdge: String): TStrings;
var
  i: Integer;
  Last, Test: String;
  Connections: TStrings;
  LCorners, LEdges: TStrings;
begin
  LCorners := Self.Corners;
  LEdges := Self.Edges;
  try
    Result := TStringList.Create;
    Result.Add(Corner);
    Result.Add(FirstEdge);
    Last := Result[Result.Count-1];
    while (Corners.IndexOf(Last) < 0) do
    begin
      Connections := Self[Last];
      for i := 0 to Connections.Count-1 do
      begin
        Test := Connections[i];
        if ((Result.IndexOf(Test) < 0) 
          and ((LCorners.IndexOf(Test) >= 0) or (LEdges.IndexOf(Test) >= 0)) ) then
        begin
          Result.Add(Test);
          Last := Test;
          Break;
        end;
      end;
    end;
  finally
    LCorners.Free; LEdges.Free;
  end;
end;

function TGrid.MoveIn(const Nav: TNavPoint):  TNavPoint;
var
  Test, TestNext: String;
  CurConnections, NextConnections: TStrings;
begin
  CurConnections := Self[Nav.Cur];
  for Test in CurConnections do
  begin
    if ((Test = Nav.Prev) or (Test = Nav.Left) or (Test = Nav.Right) ) then continue;
    NextConnections := Self[Test];
    Result.Cur := Test;
    Result.Prev := Nav.Cur;
    for TestNext in NextConnections do
    begin
      if (TestNext = Nav.Cur) then continue;
      if (Self[TestNext].IndexOf(Nav.Left) >= 0) then Result.Left := TestNext;
      if (Self[TestNext].IndexOf(Nav.Right) >= 0) then Result.Right := TestNext;
    end;
  end;

end;

function TGrid.FindCenter(): String;
var
  LCorners, LEdges: TStrings;
  Corner, HalfWay: String;
  CornerConnections, LeftPath, RightPath: TStrings;
  LeftLength, RightLength, MoveCount: Integer;
  CurNav: TNavPoint;

begin
  LCorners := Self.Corners;
  LEdges := Self.Edges;
  try
    Corner := Corners[0];
    CornerConnections := Self[Corner];
    LeftPath := Self.FindSide(Corner, CornerConnections[0]);
    RightPath := Self.FindSide(Corner, CornerConnections[1]);

    LeftLength := LeftPath.Count;
    RightLength := RightPath.Count;
    
    // Walk halfway down a side
    WriteLn('Left: ', LeftPath.CommaText);
    WriteLn('Right: ', RightPath.CommaText);
    WriteLn('Left Halfway: ', LeftLength div 2);
    HalfWay := LeftPath[LeftLength div 2];
    CurNav := TNavPoint.Create(HalfWay, LeftPath[LeftLength div 2-1], LeftPath[LeftLength div 2 + 1], '');

    // Walk halfway in
    MoveCount := RightLength div 2;
    while (MoveCount > 0) do
    begin
      CurNav := MoveIn(CurNav);
      dec(MoveCount);
    end;

    Result := CurNav.Cur;

  // travers inside halfway, return that node
  finally
    LCorners.Free; LEdges.Free;
    LeftPath.Free; RightPath.Free;
  end;
end;

function TGrid.RealizeArray(): TGridArray;
var
  LCorners, LEdges, LeftPath, RightPath, LastRightPath, CornerConnections: TStrings;
  row, col, LeftLength, RightLength: Integer;
  CurNav: TNavPoint;
  Corner, LastDirection: String;

  procedure PrintArray(const AGrid: TGridArray);
  var
    Node: String;
    Point: TPoint;
  begin
    for Node in AGrid.Keys do
    begin
      Point := AGrid[Node];
      WriteLn(Node, '->', Point.X, ',', Point.Y); 
    end;
  end;
  
begin
  LCorners := Self.Corners;
  LEdges := Self.Edges;
  Result := TGridArray.Create;
  try
    Corner := Corners[0];
    CornerConnections := Self[Corner];
    LeftPath := Self.FindSide(Corner, CornerConnections[0]);
    RightPath := Self.FindSide(Corner, CornerConnections[1]);
    CornerConnections := Self[LeftPath[LeftPath.Count-1]];
    if (LeftPath.IndexOf(CornerConnections[0]) < 0) 
    then LastDirection := CornerConnections[0]
    else LastDirection := CornerConnections[1];
    LastRightPath := Self.FindSide(LeftPath[LeftPath.Count-1], LastDirection);

    LeftLength := LeftPath.Count;
    RightLength := RightPath.Count;
    //Fill out those edges
    for row := 0 to LeftLength-1 do
    begin
      Result.Add(LeftPath[row], TPoint.Create(row, 0)); 
    end;
    for col := 1 to RightLength-1 do
    begin
      Result.Add(RightPath[col], TPoint.Create(0, col));
    end;  
    for col := 1 to RightLength-1 do
    begin
      Result.Add(LastRightPath[col], TPoint.Create(LeftPath.Count-1, col));
    end;

    //Now for each row, fill across
    for row := 1 to LeftLength-2 do
    begin
      CurNav := TNavPoint.Create(LeftPath[row], LeftPath[row-1], LeftPath[row+1], LeftPath[row-1]);
      for col := 1 to RightLength-1 do
      begin
        CurNav := MoveIn(CurNav);
        Result.Add(CurNav.Cur, TPoint.Create(row, col));
      end;
    end;
  
    //PrintArray(Result);
  finally
    LCorners.Free; LEdges.Free;
  end;
end;

function FindPointFrom(const AGrid: TGridArray; const APoints: TCoordinates; const AKey: String): TPoint;

  type
  TVector = record
    X: Int64;
    Y: Int64;
  end;
  function VectorFromTo(const A, B: TPoint): TVector;
  begin
    Result.X := Int64(B.X) - A.X;
    Result.Y := Int64(B.Y) - A.Y;
  end;
  function Determinant(const U, V: TVector): Int64;
  begin
    Result := U.X * V.Y - U.Y * V.X;
  end;

var
  Point: TPoint;
  FoundPoints: TCoordinates;
  GridPoint: TCoordinate;
  i: Integer;
  u,v,targetVec: TVector;
  det, AlphaNum, BetaNum: Int64;
  XNum, YNum, X64, Y64: Int64;
begin

  SetLength(FoundPoints, Length(APoints));
  for i := 0 to Length(APoints)-1 do
  begin
    GridPoint.Key := APoints[i].Key;
    GridPoint.Value := AGrid[APoints[i].Key];
    FoundPoints[i] := GridPoint;
  end;

  u := VectorFromTo(FoundPoints[0].Value, FoundPoints[1].Value);
  v := VectorFromTo(FoundPoints[0].Value, FoundPoints[2].Value);
  det := Determinant(u, v);
  if det = 0 then
  raise Exception.Create('Anchor positions are collinear');

  targetVec := VectorFromTo(FoundPoints[0].Value, AGrid[AKey]);
  AlphaNum := Determinant(targetVec, v);
  BetaNum := Determinant(u, targetVec);

  XNum := Int64(APoints[0].Value.X) * det 
          + AlphaNum * (Int64(Apoints[1].Value.X) - APoints[0].Value.X)
          + BetaNum * (Int64(Apoints[2].Value.X) - APoints[0].Value.X);
  YNum := Int64(APoints[0].Value.Y) * det 
          + AlphaNum * (Int64(Apoints[1].Value.Y) - APoints[0].Value.Y)
          + BetaNum * (Int64(Apoints[2].Value.Y) - APoints[0].Value.Y);

  X64 := XNum div det;
  Y64 := YNum div det;

  Result := TPoint.Create(X64, Y64); 

end;

function SolvePart1(const InputLines: TStrings): String;
var
  Grid: TGrid;
  Center: String;
begin
  Grid := TGrid.Create(InputLines);
  try
    Center := Grid.FindCenter();
    //Result := 'Not implemented';
  finally
    Grid.Free;
  end;
  Result := Center;
end;

function SolvePart2(const InputLines: TStrings; const IsExample: Boolean): String;
var
  Grid: TGrid;
  GridArray: TGridArray;
  Points: TCoordinates;
  Point: TPoint;
  TargetID: String;

  function MakeCoordinate(const AKey: String; const AValue: TPoint): TCoordinate;
  begin
    Result.Key := AKey;
    Result.Value := AValue;
  end;

begin
  Grid := TGrid.Create(InputLines);
  try
    GridArray := Grid.RealizeArray();
    try
      if IsExample then
      begin
        Points := TCoordinates.Create(
          MakeCoordinate('1', TPoint.Create(11, 20)),
          MakeCoordinate('2', TPoint.Create(10, 22)),
          MakeCoordinate('3', TPoint.Create(12, 20)));
        TargetID := '7';
      end
      else
      begin
        Points := TCoordinates.Create(
          MakeCoordinate('1', TPoint.Create(47, 30)),
          MakeCoordinate('2', TPoint.Create(29, 59)),
          MakeCoordinate('3', TPoint.Create(56, 35)));
        TargetID := '2026';
      end;
      Point := FindPointFrom(GridArray, Points, TargetID);
      Result := Format('%d,%d', [Point.X, Point.Y]);
    finally
      GridArray.Free;
    end;
  finally
    Grid.Free;
  end;
end;
end.
