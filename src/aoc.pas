program Aoc2026;
{$mode objfpc}{$H+}

uses
  Classes,
  SysUtils,
  AocInput,
  Day01 , Day02, Day03, Day04, Day05, Day06, Day07, Day08, Day09{ ADD-DAY-USES };

  procedure PrintUsage;
  begin
    WriteLn(ErrOutput, 'Usage: aoc <day> <part> [--example|--input]');
    WriteLn(ErrOutput, 'The real input is used when no input option is supplied.');
  end;

  function IsDayAdded(const DayNumber: integer): boolean;
  begin
    case DayNumber of
      1: Result := True;
            2: Result := True;
        3: Result := True;
        4: Result := True;
        5: Result := True;
        6: Result := True;
        7: Result := True;
        8: Result := True;
        9: Result := True;
    { ADD-DAY-SUPPORT }
      else
        Result := False;
    end;
  end;

  function SolveDay(const DayNumber, PartNumber: integer;
  const InputLines: TStrings; const IsExample: Boolean): string;
  begin
    case DayNumber of
      1:
        if PartNumber = 1 then
          Result := Day01.SolvePart1(InputLines)
        else
          Result := Day01.SolvePart2(InputLines);
            2:
      if PartNumber = 1 then
        Result := Day02.SolvePart1(InputLines)
      else
        Result := Day02.SolvePart2(InputLines);
        3:
      if PartNumber = 1 then
        Result := Day03.SolvePart1(InputLines)
      else
        Result := Day03.SolvePart2(InputLines);
        4:
      if PartNumber = 1 then
        Result := Day04.SolvePart1(InputLines)
      else
        Result := Day04.SolvePart2(InputLines);
        5:
      if PartNumber = 1 then
        Result := Day05.SolvePart1(InputLines)
      else
        Result := Day05.SolvePart2(InputLines);
        6:
      if PartNumber = 1 then
        Result := Day06.SolvePart1(InputLines)
      else
        Result := Day06.SolvePart2(InputLines, IsExample);
        7:
      if PartNumber = 1 then
        Result := Day07.SolvePart1(InputLines)
      else
        Result := Day07.SolvePart2(InputLines);
        8:
      if PartNumber = 1 then
        Result := Day08.SolvePart1(InputLines)
      else
        Result := Day08.SolvePart2(InputLines);
        9:
      if PartNumber = 1 then
        Result := Day09.SolvePart1(InputLines)
      else
        Result := Day09.SolvePart2(InputLines);
    { ADD-DAY-DISPATCH }
      else
        raise Exception.CreateFmt('Day %d has not been added yet.', [DayNumber]);
    end;
  end;

var
  DayNumber: integer;
  PartNumber: integer;
  InputName: string;
  InputPath: string;
  InputDir: string;
  ProjectRoot: string;
  InputLines: TStringList;
  Answer: string;
  IsExample: Boolean;
begin
  if (ParamCount < 2) or (ParamCount > 3) then
  begin
    PrintUsage;
    Halt(2);
  end;

  if not TryStrToInt(ParamStr(1), DayNumber) or not
    TryStrToInt(ParamStr(2), PartNumber) then
  begin
    PrintUsage;
    Halt(2);
  end;

  if (DayNumber < 1) or (PartNumber < 1) or (PartNumber > 2) then
  begin
    PrintUsage;
    Halt(2);
  end;

  InputName := 'input.txt';
  IsExample := False;
  if ParamCount = 3 then
  begin
    if ParamStr(3) = '--example' then
    begin
      InputName := 'example.txt';
      IsExample := True;
    end
    else if ParamStr(3) <> '--input' then
    begin
      PrintUsage;
      Halt(2);
    end;
  end;

  if not IsDayAdded(DayNumber) then
  begin
    WriteLn(ErrOutput, 'Day ', DayNumber, ' has not been added yet.');
    Halt(2);
  end;

  ProjectRoot := ExtractFileDir(ExtractFileDir(ExpandFileName(ParamStr(0))));
  InputDir := IncludeTrailingPathDelimiter(ProjectRoot) + 'data' +
    PathDelim + 'day' + Format('%.2d', [DayNumber]) + PathDelim;
  InputPath := InputDir + InputName;

  { Some days have a different example per part: fall back to exampleN.txt. }
  if (InputName = 'example.txt') and not FileExists(InputPath) then
  begin
    InputPath := InputDir + Format('example%d.txt', [PartNumber]);
    if not FileExists(InputPath) then
    begin
      WriteLn(ErrOutput, 'Input file not found: ', InputDir, 'example.txt (or ',
        ExtractFileName(InputPath), ')');
      Halt(1);
    end;
  end;

  try
    InputLines := LoadInputLines(InputPath);
    try
      Answer := SolveDay(DayNumber, PartNumber, InputLines, IsExample);
      WriteLn('Day ', Format('%.2d', [DayNumber]), ', Part ', PartNumber, ': ', Answer);
    finally
      InputLines.Free;
    end;
  except
    on Error: Exception do
    begin
      WriteLn(ErrOutput, Error.Message);
      Halt(1);
    end;
  end;
end.
