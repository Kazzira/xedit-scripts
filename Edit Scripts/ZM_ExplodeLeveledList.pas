{
    Explode Leveled List
    Author: Zachary D Meyer
}
unit ZM_ExplodeLeveledList;

///////////////////////////////////////////////////////////////////////////////
// Variables
///////////////////////////////////////////////////////////////////////////////
var
    removedEntryList: TList;


///////////////////////////////////////////////////////////////////////////////
// CheckThatEntriesEquals100
///////////////////////////////////////////////////////////////////////////////
procedure CheckThatEntriesEquals100(leveledListEntries: IInterface);
var
    cnt: integer;
    i: integer;
    entry: IInterface;
    countElement: IInterface;
    elementCount: integer;
    totalCount: integer;
begin
    cnt := ElementCount(leveledListEntries);
    totalCount := 0;

    for i := 0 to cnt - 1 do
    begin
        entry := ElementByIndex(leveledListEntries, i);
        countElement := ElementByPath(entry, 'LVLO\Level');

        if Assigned(countElement) then
        begin
            elementCount := GetNativeValue(countElement);
            totalCount := totalCount + elementCount;
        end;
    end;

    if totalCount <> 100 then
    begin
        AddMessage('Error: Total count of entries in leveled list ' + Name(leveledListEntries) + ' is ' + IntToStr(totalCount) + ', not 100.');
        Exit;
    end;
end;


///////////////////////////////////////////////////////////////////////////////
// HandleEntry
///////////////////////////////////////////////////////////////////////////////
procedure HandleEntry(leveledListEntries, entry: IInterface);
var
    countElement: IInterface;
    elementCount: integer;
    i: integer;
begin
    countElement := ElementByPath(entry, 'LVLO\Level');

    if Assigned(countElement) then
    begin
        elementCount := GetNativeValue(countElement);
        SetNativeValue(countElement, 1);
    end
    else
    begin
        Exit;
    end;

    for i := 1 to elementCount - 1 do
    begin
        ElementAssign(leveledListEntries, LowInteger, entry, False);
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
begin
    CheckThatEntriesEquals100(leveledListEntries);

    cnt := ElementCount(leveledListEntries);

    if cnt = 0 then
    begin
        AddMessage('No entries found in leveled list ' + Name(leveledListEntries) + ', skipping.');
        Exit;
    end;

    for i := 0 to cnt - 1 do
    begin
        entry := ElementByIndex(leveledListEntries, i);
        If Assigned(entry) then
            removedEntryList.Add(entry);
    end;

    for i := 0 to removedEntryList.Count - 1 do
    begin
        HandleEntry(leveledListEntries, ObjectToElement(removedEntryList.Items[i]));
    end;
end;


///////////////////////////////////////////////////////////////////////////////
// Finalize
///////////////////////////////////////////////////////////////////////////////
function Finalize: integer;
begin
    removedEntryList.Free;
    Result := 0;
end;


///////////////////////////////////////////////////////////////////////////////
// Initialize
///////////////////////////////////////////////////////////////////////////////
function Initialize: integer;
begin
    Result := 0;
    removedEntryList := TList.Create;
end;


///////////////////////////////////////////////////////////////////////////////
// Process
///////////////////////////////////////////////////////////////////////////////
function Process(e: IInterface): integer;
var
    entryList: IInterface;
    entry: IInterface;
    newEntry: IInterface;
    countElement: IInterface;
    elementCount: integer;
    cnt: integer;
begin
    Result := 0;

    //
    // Make sure we are working with a leveled list
    //
    if (Signature(e) <> 'LVLI') AND (Signature(e) <> 'LVLN') AND (Signature(e) <> 'LVSP') then
    begin
        AddMessage('Record ' + Name(e) + ' is not a leveled list, skipping.');
        Exit;
    end;

    entryList := ElementByName(e, 'Leveled List Entries');
    cnt := ElementCount(entryList);

    if Assigned(entryList) then
    begin
        ProcessEntryList(e, entryList);
    end
    else
    begin
        AddMessage('No entries found in leveled list ' + Name(e) + ', skipping.');
        Exit;
    end;

end;


end.