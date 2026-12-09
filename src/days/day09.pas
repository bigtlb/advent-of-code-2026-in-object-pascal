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

function SolvePart1(const InputLines: TStrings): String;
var
  CircuitBoard: TCircuitBoard;
begin
  CircuitBoard := ParseBoard(InputLines);
  FindKnownTraces(CircuitBoard);
  Result := ScoreBoardPrintingTime(CircuitBoard);
end;

function SolvePart2(const InputLines: TStrings): String;
begin
  Result := 'Not implemented';
end;

end.
