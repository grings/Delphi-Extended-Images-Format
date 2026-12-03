unit Cod.Imaging.PNGUtils;

interface
  uses
    {$IFDEF MSWINDOWS}Windows, {$ENDIF}Types, Classes, SysUtils, DateUtils,
    Vcl.Imaging.pngimage;

function GetPNGImageTextField(FilePath: string; FieldName: string; out ResultValue: string): boolean;
procedure SetPNGImageTextField(FilePath: string; FieldName: string; NewValue: string);

function GetPNGImageTimeField(FilePath: string; out ResultValue: TDateTime): boolean;
procedure SetPNGImageTimeField(FilePath: string; NewValue: TDateTime);

implementation

function GetPNGImageTextField(FilePath: string; FieldName: string; out ResultValue: string): boolean;
var
  Png: TPngImage;
  i: Integer;
begin
  Result := false;
  Png := TPngImage.Create;
  try
    Png.LoadFromFile(FilePath);
    for i := 0 to Png.Chunks.Count - 1 do
      if (Png.Chunks.Item[i] is TChunkText) then
        if (TChunkText(Png.Chunks.Item[i]).Keyword = FieldName) then begin
          ResultValue := TChunkText(Png.Chunks.Item[i]).Text;

          Exit( true );
        end;
  finally
    Png.Free;
  end;
end;

procedure SetPNGImageTextField(FilePath: string; FieldName: string; NewValue: string);
var
  Png: TPngImage;
  Chunk: TChunkText;
  i: Integer;
begin
  Png := TPngImage.Create;
  try
    Png.LoadFromFile(FilePath);

    // Find existing
    Chunk := nil;
    for i := Png.Chunks.Count - 1 downto 0 do
      if (Png.Chunks.Item[i] is TChunkText) and
         (TChunkText(Png.Chunks.Item[i]).Keyword = FieldName) then begin
           Chunk := TChunkText(Png.Chunks.Item[i]);
           Break;
         end;

    // Add new chunk
    if Chunk = nil then begin
      Chunk := Png.Chunks.Add(TChunkText) as TChunkText;
      Chunk.Keyword := FieldName;
    end;

    // Modify
    Chunk.Text := NewValue;

    // Save
    Png.SaveToFile(FilePath);
  finally
    Png.Free;
  end;
end;

function GetPNGImageTimeField(FilePath: string; out ResultValue: TDateTime): boolean;
var
  Png: TPngImage;
  i: Integer;
begin
  Result := false;
  Png := TPngImage.Create;
  try
    Png.LoadFromFile(FilePath);
    for i := 0 to Png.Chunks.Count - 1 do begin
      OutputDebugString(PChar( Png.Chunks.Item[i].ClassName ));
      if (Png.Chunks.Item[i] is TChunktIME) then begin
          with TChunktIME(Png.Chunks.Item[i]) do
            ResultValue := EncodeDateTime(Year, Month, Day, Hour, Minute, Second, 0);

          Exit( true );
        end;
    end;
  finally
    Png.Free;
  end;
end;

procedure SetPNGImageTimeField(FilePath: string; NewValue: TDateTime);
var
  Png: TPngImage;
  Chunk: TChunktIME;
  i: Integer;
begin
  Png := TPngImage.Create;
  try
    Png.LoadFromFile(FilePath);

    // Find existing
    Chunk := nil;
    for i := Png.Chunks.Count - 1 downto 0 do
      if (Png.Chunks.Item[i] is TChunktIME) then begin
         Chunk := TChunktIME(Png.Chunks.Item[i]);
         Break;
       end;

    // Add new chunk
    if Chunk = nil then
      Chunk := Png.Chunks.Add(TChunktIME) as TChunktIME;

    // Modify
    var YY, MM, DD, H, M, S, MS: word;
    DecodeDateTime(NewValue, YY, MM, DD, H, M, S, MS);

    Chunk.Year := YY;
    Chunk.Month := MM;
    Chunk.Day := DD;
    Chunk.Hour := H;
    Chunk.Minute := M;
    Chunk.Second := S;

    // Save
    Png.SaveToFile(FilePath);
  finally
    Png.Free;
  end;
end;

end.