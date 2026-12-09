unit Day09;
{$mode objfpc}{$H+}

interface

uses
  Classes;

function SolvePart1(const InputLines: TStrings): String;
function SolvePart2(const InputLines: TStrings): String;

implementation
uses
  SysUtils;

type
  TTraceType = (ttBlocked, ttUnknown, ttHorizontal, ttVertical, ttLeftBottom, ttRightBottom, ttLeftTop, ttRightTop);
  TDirections = (dtUp, dtDown, dtLeft, dtRight);
  TDirectionSet = set of TDirections;
  TCircuitBoard = array of array of TTraceType;

function ParseBoard(const InputLines: TStrings): TCircuitBoard;
var
  Row, Col: Integer;
begin
  SetLength(Result, InputLines.Count, Length(InputLines[0]));
  for Row := 0 to InputLines.Count - 1 do
    for Col := 0 to Length(InputLines[0]) - 1 do
      case InputLines[Row][Col + 1] of
        '#': Result[Row, Col] := ttBlocked;
        '.': Result[Row, Col] := ttUnknown;
        '-': Result[Row, Col] := ttHorizontal;
        '|': Result[Row, Col] := ttVertical;
        'F': Result[Row, Col] := ttRightBottom;
        '7': Result[Row, Col] := ttLeftBottom;
        'L': Result[Row, Col] := ttRightTop;
        'J': Result[Row, Col] := ttLeftTop;
      end;
end;

procedure PrintCircuitBoard(const CircuitBoard: TCircuitBoard);
var
  Row, Col: Integer;
begin
  for Row := 0 to High(CircuitBoard) do
  begin
    for Col := 0 to High(CircuitBoard[Row]) do
    begin
      case CircuitBoard[Row, Col] of
        ttBlocked: Write('#');
        ttUnknown: Write('.');
        ttHorizontal: Write('-');
        ttVertical: Write('|');
        ttRightBottom: Write('F');
        ttLeftBottom: Write('7');
        ttRightTop: Write('L');
        ttLeftTop: Write('J');
      end;
    end;
    Writeln;
  end;
end;

procedure FindKnownTraces(var CircuitBoard: TCircuitBoard);
var
  Row, Col, Changed: Integer;
  BlockedDirections: TDirectionSet;
  RequiredDirections: TDirectionSet;

  function FindBlockedDirections(Row, Col: Integer): TDirectionSet;
  var
    TestType : TTraceType;
  begin
    Result := [];

    // Check Above
    if (Row = 0) then
      TestType := ttBlocked
    else
      TestType := CircuitBoard[Row - 1, Col];
    if (TestType = ttBlocked) or (TestType = ttHorizontal) or (TestType = ttLeftTop) or (TestType = ttRightTop) then
      Include(Result, dtUp);

    // Check Below
    if (Row = High(CircuitBoard)) then
      TestType := ttBlocked
    else
      TestType := CircuitBoard[Row + 1, Col];
    if (TestType = ttBlocked) or (TestType = ttHorizontal) or (TestType = ttLeftBottom) or (TestType = ttRightBottom) then
      Include(Result, dtDown);

    // Check Left
    if (Col = 0) then
      TestType := ttBlocked
    else
      TestType := CircuitBoard[Row, Col - 1];
    if (TestType = ttBlocked) or (TestType = ttVertical) or (TestType = ttLeftTop) or (TestType = ttLeftBottom) then
      Include(Result, dtLeft);

    // Check Right
    if (Col = High(CircuitBoard[Row])) then
      TestType := ttBlocked
    else
      TestType := CircuitBoard[Row, Col + 1];
    if (TestType = ttBlocked) or (TestType = ttVertical) or (TestType = ttRightTop) or (TestType = ttRightBottom) then
      Include(Result, dtRight);
  end;

  function FindRequiredDirections(Row, Col: Integer): TDirectionSet;
 var
    TestType : TTraceType;
  begin
    Result := [];

    // Check Above
    if (Row = 0) then
      TestType := ttBlocked
    else
      TestType := CircuitBoard[Row - 1, Col];
    if (TestType = ttVertical) or (TestType = ttLeftBottom) or (TestType = ttRightBottom) then
      Include(Result, dtUp);

    // Check Below
    if (Row = High(CircuitBoard)) then
      TestType := ttBlocked
    else
      TestType := CircuitBoard[Row + 1, Col];
    if (TestType = ttVertical) or (TestType = ttLeftTop) or (TestType = ttRightTop) then
      Include(Result, dtDown);

    // Check Left
    if (Col = 0) then
      TestType := ttBlocked
    else
      TestType := CircuitBoard[Row, Col - 1];
    if (TestType = ttHorizontal) or (TestType = ttRightTop) or (TestType = ttRightBottom) then
      Include(Result, dtLeft);

    // Check Right
    if (Col = High(CircuitBoard[Row])) then
      TestType := ttBlocked
    else
      TestType := CircuitBoard[Row, Col + 1];
    if (TestType = ttHorizontal) or (TestType = ttLeftTop) or (TestType = ttLeftBottom) then
      Include(Result, dtRight);   
  end;

  function CountDirections(const Directions: TDirectionSet): Integer;
  var
    D: TDirections;
  begin
    Result := 0;
    for D in Directions do
      Inc(Result);
  end;

begin
  repeat
    Changed := 0;
    for Row := 0 to High(CircuitBoard) do
      for Col := 0 to High(CircuitBoard[Row]) do
      begin
        if CircuitBoard[Row, Col] = ttUnknown then
        begin
          BlockedDirections := FindBlockedDirections(Row, Col);
          if CountDirections(BlockedDirections) >= 3 then
            Continue; // Cannot place a trace here
          RequiredDirections := FindRequiredDirections(Row, Col);

          if CountDirections(RequiredDirections) = 2 then
          begin
            // If there are only two allowed directions use those
            if (CountDirections(RequiredDirections) = 2) then
            begin
              if (dtUp in RequiredDirections) and (dtDown in RequiredDirections) then
              begin
                CircuitBoard[Row, Col] := ttVertical;
                Inc(Changed);
              end
              else if (dtLeft in RequiredDirections) and (dtRight in RequiredDirections) then
              begin
                CircuitBoard[Row, Col] := ttHorizontal;
                Inc(Changed);
              end
              else if (dtUp in RequiredDirections) and (dtLeft in RequiredDirections) then
              begin
                CircuitBoard[Row, Col] := ttLeftTop;
                Inc(Changed);
              end
              else if (dtUp in RequiredDirections) and (dtRight in RequiredDirections) then
              begin
                CircuitBoard[Row, Col] := ttRightTop;
                Inc(Changed);
              end
              else if (dtDown in RequiredDirections) and (dtLeft in RequiredDirections) then
              begin
                CircuitBoard[Row, Col] := ttLeftBottom;
                Inc(Changed);
              end
              else if (dtDown in RequiredDirections) and (dtRight in RequiredDirections) then
              begin
                CircuitBoard[Row, Col] := ttRightBottom;
                Inc(Changed);
              end;
            end;
          end
          else if CountDirections(BlockedDirections) = 2 then
          begin
            // Determine the trace type based on the two unblocked directions
            if (dtUp in BlockedDirections) and (dtDown in BlockedDirections) then
            begin
              CircuitBoard[Row, Col] := ttHorizontal;
              Inc(Changed);
            end
            else if (dtLeft in BlockedDirections) and (dtRight in BlockedDirections) then
            begin
              CircuitBoard[Row, Col] := ttVertical;
              Inc(Changed);
            end
            else if (dtUp in BlockedDirections) and (dtLeft in BlockedDirections) then
            begin
              CircuitBoard[Row, Col] := ttRightBottom;
              Inc(Changed);
            end
            else if (dtUp in BlockedDirections) and (dtRight in BlockedDirections) then
            begin
              CircuitBoard[Row, Col] := ttLeftBottom;
              Inc(Changed);
            end
            else if (dtDown in BlockedDirections) and (dtLeft in BlockedDirections) then
            begin
              CircuitBoard[Row, Col] := ttRightTop;
              Inc(Changed);
            end
            else if (dtDown in BlockedDirections) and (dtRight in BlockedDirections) then
            begin
              CircuitBoard[Row, Col] := ttLeftTop;
              Inc(Changed);
            end;
          end;
        end;
      end;
    // PrintCircuitBoard(CircuitBoard);
    // WriteLn('Changed: ', Changed);
  until Changed = 0;
  PrintCircuitBoard(CircuitBoard);
end;

function ScoreBoardPrintingTime(const CircuitBoard: TCircuitBoard): String;
var
  Row, Col: Integer;
  Score: Int64;
  CellMultipler: Integer;
begin
  Result := '';
  Score := 0;
  for Row := 0 to High(CircuitBoard) do
    for Col := 0 to High(CircuitBoard[Row]) do
    begin
      CellMultipler := 1 + Row + Col * 1000;
      case CircuitBoard[Row, Col] of
        ttVertical: Score := Score + 2 * CellMultipler;
        ttHorizontal: Score := Score + 3 * CellMultipler;
        ttRightBottom: Score := Score + 5 * CellMultipler;
        ttLeftBottom: Score := Score + 7 * CellMultipler;
        ttRightTop: Score := Score + 11 * CellMultipler;
        ttLeftTop: Score := Score + 13 * CellMultipler;
      end;
    end;
  Result := IntToStr(Score);
end;


{ ---------- Part 2: complete the board as one closed loop ---------- }

type
  TEdgeState = (esUnknown, esOn, esOff);

  TLoopState = record
    Edges: array of TEdgeState; // horizontal edges [0..CellCount), vertical edges [CellCount..2*CellCount)
    OnCount: array of Integer;  // number of On edges touching each cell
    Partner: array of Integer;  // other end of a path segment (only valid when OnCount = 1)
    OnEdgeTotal: Integer;
  end;

function CloneLoopState(const State: TLoopState): TLoopState;
begin
  Result.Edges := Copy(State.Edges);
  Result.OnCount := Copy(State.OnCount);
  Result.Partner := Copy(State.Partner);
  Result.OnEdgeTotal := State.OnEdgeTotal;
end;

function TileDirections(const TraceType: TTraceType): TDirectionSet;
begin
  case TraceType of
    ttVertical: Result := [dtUp, dtDown];
    ttHorizontal: Result := [dtLeft, dtRight];
    ttRightBottom: Result := [dtDown, dtRight];
    ttLeftBottom: Result := [dtDown, dtLeft];
    ttRightTop: Result := [dtUp, dtRight];
    ttLeftTop: Result := [dtUp, dtLeft];
  else
    Result := [];
  end;
end;

function TileFromDirections(const Directions: TDirectionSet): TTraceType;
begin
  if Directions = [dtUp, dtDown] then
    Result := ttVertical
  else if Directions = [dtLeft, dtRight] then
    Result := ttHorizontal
  else if Directions = [dtDown, dtRight] then
    Result := ttRightBottom
  else if Directions = [dtDown, dtLeft] then
    Result := ttLeftBottom
  else if Directions = [dtUp, dtRight] then
    Result := ttRightTop
  else if Directions = [dtUp, dtLeft] then
    Result := ttLeftTop
  else
    Result := ttUnknown;
end;

function RepairBoard(var CircuitBoard: TCircuitBoard): Boolean;
var
  Width, Height, CellCount, TraceCellCount: Integer;
  IsTraceCell: array of Boolean;
  Worklist: array of Integer;
  WorkCount: Integer;
  State, Solution: TLoopState;
  Cell, Edge: Integer;
  Dir: TDirections;
  Directions: TDirectionSet;

  function EdgeOf(Cell: Integer; Dir: TDirections): Integer;
  var
    R, C: Integer;
  begin
    R := Cell div Width;
    C := Cell mod Width;
    Result := -1;
    case Dir of
      dtUp: if R > 0 then Result := CellCount + (R - 1) * Width + C;
      dtDown: if R < Height - 1 then Result := CellCount + R * Width + C;
      dtLeft: if C > 0 then Result := R * Width + C - 1;
      dtRight: if C < Width - 1 then Result := R * Width + C;
    end;
  end;

  function NeighbourOf(Cell: Integer; Dir: TDirections): Integer;
  begin
    Result := -1;
    case Dir of
      dtUp: Result := Cell - Width;
      dtDown: Result := Cell + Width;
      dtLeft: Result := Cell - 1;
      dtRight: Result := Cell + 1;
    end;
  end;

  procedure PushCell(Cell: Integer);
  begin
    if WorkCount = Length(Worklist) then
      SetLength(Worklist, WorkCount * 2 + 16);
    Worklist[WorkCount] := Cell;
    Inc(WorkCount);
  end;

  // Sets an edge, keeping path-segment ends up to date.
  // Returns False if this breaks a rule (conflict, T-junction, or closing a loop too early).
  function SetEdge(var State: TLoopState; Edge: Integer; Value: TEdgeState): Boolean;
  var
    A, B, EndA, EndB: Integer;
  begin
    if State.Edges[Edge] = Value then
      Exit(True);
    if State.Edges[Edge] <> esUnknown then
      Exit(False);

    if Edge < CellCount then
    begin
      A := Edge;
      B := Edge + 1;
    end
    else
    begin
      A := Edge - CellCount;
      B := A + Width;
    end;

    if Value = esOn then
    begin
      if not (IsTraceCell[A] and IsTraceCell[B]) then
        Exit(False);
      if (State.OnCount[A] >= 2) or (State.OnCount[B] >= 2) then
        Exit(False);

      if State.OnCount[A] = 0 then EndA := A else EndA := State.Partner[A];
      if State.OnCount[B] = 0 then EndB := B else EndB := State.Partner[B];

      if EndA = B then
      begin
        // Joining the two ends of one segment closes a loop:
        // only allowed if it is the last edge of the single big loop
        if State.OnEdgeTotal + 1 <> TraceCellCount then
          Exit(False);
      end
      else
      begin
        State.Partner[EndA] := EndB;
        State.Partner[EndB] := EndA;
      end;

      Inc(State.OnCount[A]);
      Inc(State.OnCount[B]);
      Inc(State.OnEdgeTotal);
      PushCell(EndA);
      PushCell(EndB);
    end;

    State.Edges[Edge] := Value;
    PushCell(A);
    PushCell(B);
    Result := True;
  end;

  // Applies the local rules to one cell. Returns False on a contradiction.
  function CheckCell(var State: TLoopState; Cell: Integer): Boolean;
  var
    Dir: TDirections;
    Edge, OnEdges, UnknownEdges: Integer;
  begin
    Result := True;
    if not IsTraceCell[Cell] then
      Exit;

    OnEdges := 0;
    UnknownEdges := 0;
    for Dir := Low(TDirections) to High(TDirections) do
    begin
      Edge := EdgeOf(Cell, Dir);
      if Edge < 0 then
        Continue;
      case State.Edges[Edge] of
        esOn: Inc(OnEdges);
        esUnknown: Inc(UnknownEdges);
      end;
    end;

    if (OnEdges > 2) or (OnEdges + UnknownEdges < 2) then
      Exit(False);
    if UnknownEdges = 0 then
      Exit;

    for Dir := Low(TDirections) to High(TDirections) do
    begin
      Edge := EdgeOf(Cell, Dir);
      if (Edge < 0) or (State.Edges[Edge] <> esUnknown) then
        Continue;

      if OnEdges = 2 then
      begin
        // Already has both connections: everything else is off
        if not SetEdge(State, Edge, esOff) then
          Exit(False);
      end
      else if OnEdges + UnknownEdges = 2 then
      begin
        // Only two possible connections left: both must be on
        if not SetEdge(State, Edge, esOn) then
          Exit(False);
      end
      else if (OnEdges = 1) and (NeighbourOf(Cell, Dir) = State.Partner[Cell])
        and (State.OnEdgeTotal + 1 <> TraceCellCount) then
      begin
        // Connecting to our own segment's other end would close a small loop
        if not SetEdge(State, Edge, esOff) then
          Exit(False);
      end;
    end;
  end;

  function Propagate(var State: TLoopState): Boolean;
  var
    Cell: Integer;
  begin
    while WorkCount > 0 do
    begin
      Dec(WorkCount);
      Cell := Worklist[WorkCount];
      if not CheckCell(State, Cell) then
      begin
        WorkCount := 0;
        Exit(False);
      end;
    end;
    Result := True;
  end;

  // Propagates, and if that isn't enough, guesses an edge and recurses.
  function Search(var State: TLoopState): Boolean;
  var
    Cell, BestCell, BestScore, Score, Edge: Integer;
    Dir: TDirections;
    Trial: TLoopState;
  begin
    if not Propagate(State) then
      Exit(False);

    if State.OnEdgeTotal = TraceCellCount then
    begin
      Solution := State;
      Exit(True);
    end;

    // Branch on the unfinished cell with the fewest options, preferring segment ends
    BestCell := -1;
    BestScore := MaxInt;
    for Cell := 0 to CellCount - 1 do
    begin
      if (not IsTraceCell[Cell]) or (State.OnCount[Cell] >= 2) then
        Continue;
      Score := 0;
      for Dir := Low(TDirections) to High(TDirections) do
      begin
        Edge := EdgeOf(Cell, Dir);
        if (Edge >= 0) and (State.Edges[Edge] = esUnknown) then
          Inc(Score);
      end;
      if State.OnCount[Cell] = 0 then
        Inc(Score, 10);
      if Score < BestScore then
      begin
        BestScore := Score;
        BestCell := Cell;
      end;
    end;
    if BestCell < 0 then
      Exit(False);

    // The cell needs at least one more connection, so one of its unknown edges must be on
    for Dir := Low(TDirections) to High(TDirections) do
    begin
      Edge := EdgeOf(BestCell, Dir);
      if (Edge < 0) or (State.Edges[Edge] <> esUnknown) then
        Continue;
      Trial := CloneLoopState(State);
      if SetEdge(Trial, Edge, esOn) and Search(Trial) then
        Exit(True);
      WorkCount := 0;
    end;
    Result := False;
  end;

begin
  Result := False;
  Height := Length(CircuitBoard);
  Width := Length(CircuitBoard[0]);
  CellCount := Width * Height;
  WorkCount := 0;
  Worklist := nil;

  SetLength(IsTraceCell, CellCount);
  TraceCellCount := 0;
  for Cell := 0 to CellCount - 1 do
  begin
    IsTraceCell[Cell] := CircuitBoard[Cell div Width, Cell mod Width] <> ttBlocked;
    if IsTraceCell[Cell] then
      Inc(TraceCellCount);
  end;

  State.Edges := nil;
  State.OnCount := nil;
  State.Partner := nil;
  SetLength(State.Edges, 2 * CellCount);
  SetLength(State.OnCount, CellCount);
  SetLength(State.Partner, CellCount);
  for Edge := 0 to High(State.Edges) do
    State.Edges[Edge] := esUnknown;
  for Cell := 0 to CellCount - 1 do
  begin
    State.OnCount[Cell] := 0;
    State.Partner[Cell] := -1;
  end;
  State.OnEdgeTotal := 0;

  // Fixed information: obstructions have no edges, known traces have exactly their two
  for Cell := 0 to CellCount - 1 do
  begin
    Directions := TileDirections(CircuitBoard[Cell div Width, Cell mod Width]);
    for Dir := Low(TDirections) to High(TDirections) do
    begin
      Edge := EdgeOf(Cell, Dir);
      if Dir in Directions then
      begin
        if (Edge < 0) or not SetEdge(State, Edge, esOn) then
          Exit(False);
      end
      else if Edge >= 0 then
      begin
        if (not IsTraceCell[Cell]) or (Directions <> []) then
          if not SetEdge(State, Edge, esOff) then
            Exit(False);
      end;
    end;
  end;

  for Cell := 0 to CellCount - 1 do
    PushCell(Cell);

  if not Search(State) then
    Exit(False);

  // Turn the solved edges back into tiles
  for Cell := 0 to CellCount - 1 do
  begin
    if not IsTraceCell[Cell] then
      Continue;
    Directions := [];
    for Dir := Low(TDirections) to High(TDirections) do
    begin
      Edge := EdgeOf(Cell, Dir);
      if (Edge >= 0) and (Solution.Edges[Edge] = esOn) then
        Include(Directions, Dir);
    end;
    CircuitBoard[Cell div Width, Cell mod Width] := TileFromDirections(Directions);
  end;
  Result := True;
end;

function SolvePart1(const InputLines: TStrings): String;
var
  CircuitBoard: TCircuitBoard;
begin
  CircuitBoard := ParseBoard(InputLines);
  FindKnownTraces(CircuitBoard);
  Result := ScoreBoardPrintingTime(CircuitBoard);
end;

function SolvePart2(const InputLines: TStrings): String;
var
  CircuitBoard: TCircuitBoard;
begin
  CircuitBoard := ParseBoard(InputLines);
  if not RepairBoard(CircuitBoard) then
    Exit('No solution found');
  Result := ScoreBoardPrintingTime(CircuitBoard);
end;

end.
