{
    ZM_ImplodeLeveledList
    Author: Zachary D Meyer
}

unit ZM_ImplodeLeveledList;


///////////////////////////////////////////////////////////////////////////////
// Variables
///////////////////////////////////////////////////////////////////////////////
var
    uniqueEntryList: TList;


///////////////////////////////////////////////////////////////////////////////
// CheckRecordSignature
///////////////////////////////////////////////////////////////////////////////
function CheckRecordSignature(e: IInterface): boolean;
begin
    if (Signature(e) = 'LVLI') OR (Signature(e) = 'LVLN') OR (Signature(e) = 'LVSP') then
        Result := True
    else
    begin
        AddMessage('Record ' + Name(e) + ' is not a leveled list, skipping.');
        Result := False;
    end;
end;


///////////////////////////////////////////////////////////////////////////////
// EntryIsUnique
///////////////////////////////////////////////////////////////////////////////
function EntryIsUnique(entry: IInterface): boolean;
var
    i: integer;
    level: integer;
    ref: string;
    count: integer;
begin
    Result := True;
    for i := 0 to uniqueEntryList.Count - 1 do
    begin
        ref := GetEntryReference(ObjectToElement(uniqueEntryList.Items[i]));
        count := GetEntryCount(ObjectToElement(uniqueEntryList.Items[i]));

        if (ref = GetEntryReference(entry)) AND (count = GetEntryCount(entry)) then
        begin
            Result := False;
            Exit;
        end;
    end;
end;


///////////////////////////////////////////////////////////////////////////////
// HandleEntry
///////////////////////////////////////////////////////////////////////////////
procedure HandleEntry(entry: IInterface);
begin
    if EntryIsUnique(entry) then
        uniqueEntryList.Add(entry)
    else
        HandleNonUniqueEntry(entry);
end;


///////////////////////////////////////////////////////////////////////////////
// FindEntryIndexWithinList
///////////////////////////////////////////////////////////////////////////////
function FindEntryIndexWithinList(entry: IInterface): integer;
var
    i: integer;
    level: integer;
    ref: string;
    count: integer;
begin
    Result := -1; // Default to -1 indicating not found

    ref := GetEntryReference(entry);
    count := GetEntryCount(entry);

    for i := 0 to uniqueEntryList.Count - 1 do
    begin
        if (ref = GetEntryReference(ObjectToElement(uniqueEntryList.Items[i]))) AND
           (count = GetEntryCount(ObjectToElement(uniqueEntryList.Items[i]))) then
        begin
            Result := i;
            Exit;
        end;
    end;
end;


///////////////////////////////////////////////////////////////////////////////
// GetEntryCount
///////////////////////////////////////////////////////////////////////////////
function GetEntryCount(entry: IInterface): integer;
var
    countElement: IInterface;
begin
    countElement := ElementByPath(entry, 'LVLO\Count');
    if Assigned(countElement) then
        Result := GetNativeValue(countElement)
    else
        Result := -1; // Default count is -1 if not specified
end;


///////////////////////////////////////////////////////////////////////////////
// GetEntryReference
///////////////////////////////////////////////////////////////////////////////
function GetEntryReference(entry: IInterface): string;
var
    refElement: IInterface;
begin
    refElement := ElementByPath(entry, 'LVLO\Reference');
    if Assigned(refElement) then
        Result := GetEditValue(refElement)
    else
        Result := ''; // Indicate that the reference is not found
end;


///////////////////////////////////////////////////////////////////////////////
// HandleNonUniqueEntry
///////////////////////////////////////////////////////////////////////////////
procedure HandleNonUniqueEntry(entry: IInterface);
var
    entryIndex: integer;
begin
    entryIndex := FindEntryIndexWithinList(entry);
    if entryIndex <> -1 then
    begin
        IncrementEntryLevel(entryIndex);
        Remove(entry);
    end
    else
    begin
        AddMessage('Error: Entry not found in unique list despite being marked as non-unique.');
    end;
end;


///////////////////////////////////////////////////////////////////////////////
// IncrementEntryLevel
///////////////////////////////////////////////////////////////////////////////
procedure IncrementEntryLevel(index: integer);
var
    entry: IInterface;
    levelElement: IInterface;
    currentLevel: integer;
begin
    if (index < 0) OR (index >= uniqueEntryList.Count) then
    begin
        AddMessage('Error: Invalid index provided to IncrementEntryLevel.');
        Exit;
    end;

    entry := ObjectToElement(uniqueEntryList.Items[index]);
    levelElement := ElementByPath(entry, 'LVLO\Level');
    if Assigned(levelElement) then
    begin
        currentLevel := GetNativeValue(levelElement);
        SetNativeValue(levelElement, currentLevel + 1);
    end
    else
    begin
        AddMessage('Error: Level element not found for entry at index ' + IntToStr(index) + '.');
    end;
end;


///////////////////////////////////////////////////////////////////////////////
// ProcessEntryList
///////////////////////////////////////////////////////////////////////////////
procedure ProcessEntryList(leveledList, leveledListEntries: IInterface);
var
    cnt: integer;
    i: integer;
    entry: IInterface;
    entryIndex: integer;
begin
    cnt := ElementCount(leveledListEntries);
    for i := cnt - 1 downto 0 do
    begin
        entry := ElementByIndex(leveledListEntries, i);
        if Assigned(entry) then
        begin
            HandleEntry(entry);
        end;
    end;
end;


///////////////////////////////////////////////////////////////////////////////
// Finalize
///////////////////////////////////////////////////////////////////////////////
function Finalize: integer;
begin
    uniqueEntryList.Free;
    Result := 0;
end;


///////////////////////////////////////////////////////////////////////////////
// Initialize
///////////////////////////////////////////////////////////////////////////////
function Initialize: integer;
begin
    Result := 0;
    uniqueEntryList := TList.Create;
end;


///////////////////////////////////////////////////////////////////////////////
// Process
///////////////////////////////////////////////////////////////////////////////
function Process(e: IInterface): integer;
var
    entryList: IInterface;
begin
    Result := 0;

    if not CheckRecordSignature(e) then
        Exit;

    entryList := ElementByName(e, 'Leveled List Entries');

    if Assigned(entryList) then
        ProcessEntryList(e, entryList)
    else
    begin
        AddMessage('No entries found in leveled list ' + Name(e) + ', skipping.');
        Exit;
    end;
end;


end.