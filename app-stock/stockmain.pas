unit StockMain;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, Graphics, Dialogs, Forms, Controls, StdCtrls,
  ExtCtrls, ComCtrls, Menus, Grids, CheckLst, Spin, LCLVersion;

type
  { Gallery of stock LCL controls. Every control is drawn by the widgetset
    itself (or by the LCL, like TStringGrid); no third-party package is used.
    The layout relies on Align, so it survives HiDPI scaling and resizing. }
  TStockMainForm = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FGrid: TStringGrid;
    FImage: TImage;
    FList: TListView;
    FLog: TMemo;
    FMemo: TMemo;
    FPages: TPageControl;
    FPaint: TPaintBox;
    FWrap: TCheckBox;
    procedure AddButton(AParent: TWinControl; const ACaption: string;
      AOnClick: TNotifyEvent);
    function AddBar(AParent: TWinControl; AHeight: Integer = 36): TPanel;
    function AddRow(AParent: TWinControl; const ACaption: string;
      AHeight: Integer = 34): TPanel;
    procedure BuildChrome;
    procedure BuildDialogsPage;
    procedure BuildDrawingPage;
    procedure BuildGridPage;
    procedure BuildInfoPage;
    procedure BuildInputPage;
    procedure BuildListsPage;
    procedure BuildTextPage;
    procedure Log(const AText: string);
    function NewPage(const ACaption: string): TTabSheet;
    procedure PlaceLeft(AControl: TControl; AParent: TWinControl;
      AWidth: Integer = 0);
    function WidgetsetName: string;
    function CompilerText: string;
    function TargetText: string;
    procedure ColorDialogClick(Sender: TObject);
    procedure DirectoryDialogClick(Sender: TObject);
    procedure FontClick(Sender: TObject);
    procedure FontDialogClick(Sender: TObject);
    procedure GridAddRowClick(Sender: TObject);
    procedure HelloClick(Sender: TObject);
    procedure InputDialogClick(Sender: TObject);
    procedure ListPopupClick(Sender: TObject);
    procedure MenuAboutClick(Sender: TObject);
    procedure MenuExitClick(Sender: TObject);
    procedure MessageDialogClick(Sender: TObject);
    procedure OpenDialogClick(Sender: TObject);
    procedure PaintBoxPaint(Sender: TObject);
    procedure SaveDialogClick(Sender: TObject);
    procedure WrapClick(Sender: TObject);
  end;

var
  StockMainForm: TStockMainForm;

implementation

{$R *.lfm}

const
  SampleText =
    'The quick brown fox jumps over the lazy dog. 0123456789' + LineEnding +
    'Съешь же ещё этих мягких французских булок, да выпей чаю.' + LineEnding +
    'Every control in this window is stock LCL: it is drawn by the widgetset itself.';

  ListViewRows: array[0..5] of string = (
    'TEdit|StdCtrls|native',
    'TListView|ComCtrls|native',
    'TStringGrid|Grids|LCL-drawn',
    'TToolBar|ComCtrls|native',
    'TPageControl|ComCtrls|native',
    'TPaintBox|ExtCtrls|native canvas');

  GridHeader: array[0..3] of string = ('Component', 'Unit', 'Drawn by', 'Notes');
  GridRows: array[0..3] of string = (
    'TStringGrid|Grids|LCL|scrolls, selects, edits',
    'TListView|ComCtrls|widgetset|report view with sub-items',
    'TTreeView|ComCtrls|widgetset|hierarchical list',
    'TCheckListBox|CheckLst|LCL|list with check boxes');

{ ------------------------------------------------------------ helpers }

function TStockMainForm.WidgetsetName: string;
begin
  Result := 'other';
  {$ifdef LCLgtk2}Result := 'gtk2';{$endif}
  {$ifdef LCLgtk3}Result := 'gtk3';{$endif}
  {$ifdef LCLqt5}Result := 'qt5';{$endif}
  {$ifdef LCLqt6}Result := 'qt6';{$endif}
  {$ifdef LCLwin32}Result := 'win32';{$endif}
  {$ifdef LCLcocoa}Result := 'cocoa';{$endif}
end;

function TStockMainForm.TargetText: string;
begin
  Result := '';
  {$ifdef CPUX86_64}Result += 'x86_64';{$endif}
  {$ifdef CPUi386}Result += 'i386';{$endif}
  {$ifdef CPUAARCH64}Result += 'aarch64';{$endif}
  {$ifdef LINUX}Result += '-linux';{$endif}
  {$ifdef WINDOWS}Result += '-windows';{$endif}
  {$ifdef DARWIN}Result += '-darwin';{$endif}
end;

function TStockMainForm.CompilerText: string;
begin
  // The exact version is only visible to the compiler's own conditionals.
  Result := 'FPC ';
  {$ifdef VER3_2}
    {$if FPC_FULLVERSION = 30202}
    Result += '3.2.2';
    {$else}
    Result += '3.2';
    {$ifend}
  {$else}
    {$ifdef VER3_3}Result += '3.3';{$endif}
    {$ifdef VER4_0}Result += '4.0';{$endif}
  {$endif}
  Result += ', ' + TargetText;
end;

function TStockMainForm.AddBar(AParent: TWinControl; AHeight: Integer): TPanel;
begin
  Result := TPanel.Create(Self);
  Result.Parent := AParent;
  // LCL orders alTop siblings by their current Top; give each new bar a
  // larger Top so bars stack in creation order.
  Result.Top := (AParent.ControlCount + 1) * 100;
  Result.Align := alTop;
  Result.Height := AHeight;
  Result.BevelOuter := bvNone;
  Result.ParentBackground := True;
  Result.BorderSpacing.Around := 2;
end;

function TStockMainForm.AddRow(AParent: TWinControl; const ACaption: string;
  AHeight: Integer): TPanel;
begin
  Result := AddBar(AParent, AHeight);
  with TLabel.Create(Self) do
  begin
    Parent := Result;
    Align := alLeft;
    AutoSize := False;
    Width := 110;
    Alignment := taRightJustify;
    Layout := tlCenter;
    Caption := ACaption;
  end;
end;

procedure TStockMainForm.PlaceLeft(AControl: TControl; AParent: TWinControl;
  AWidth: Integer);
begin
  AControl.Parent := AParent;
  // LCL orders alLeft siblings by their current Left; give each new control
  // a larger Left so controls line up in creation order.
  AControl.Left := (AParent.ControlCount + 1) * 200;
  AControl.Align := alLeft;
  if AWidth > 0 then
    AControl.Width := AWidth;
  AControl.BorderSpacing.Around := 4;
end;

procedure TStockMainForm.AddButton(AParent: TWinControl; const ACaption: string;
  AOnClick: TNotifyEvent);
var
  Button: TButton;
begin
  Button := TButton.Create(Self);
  Button.Caption := ACaption;
  Button.OnClick := AOnClick;
  PlaceLeft(Button, AParent);
end;

function TStockMainForm.NewPage(const ACaption: string): TTabSheet;
begin
  Result := TTabSheet.Create(Self);
  Result.PageControl := FPages;
  Result.Caption := ACaption;
end;

procedure TStockMainForm.Log(const AText: string);
begin
  if Assigned(FLog) then
    FLog.Lines.Add(AText);
end;

{ ------------------------------------------------------------ chrome }

procedure TStockMainForm.BuildChrome;

  procedure AddMenuItem(AParent: TMenuItem; const ACaption: string;
    AOnClick: TNotifyEvent);
  var
    Item: TMenuItem;
  begin
    Item := TMenuItem.Create(AParent);
    Item.Caption := ACaption;
    Item.OnClick := AOnClick;
    AParent.Add(Item);
  end;

var
  MainMenu: TMainMenu;
  Root: TMenuItem;
  ToolBar: TToolBar;
  ToolButton: TToolButton;
  Status: TStatusBar;
  I: Integer;
begin
  MainMenu := TMainMenu.Create(Self);
  Root := TMenuItem.Create(MainMenu);
  Root.Caption := '&File';
  AddMenuItem(Root, 'E&xit', @MenuExitClick);
  MainMenu.Items.Add(Root);
  Root := TMenuItem.Create(MainMenu);
  Root.Caption := '&Help';
  AddMenuItem(Root, '&About…', @MenuAboutClick);
  MainMenu.Items.Add(Root);
  Menu := MainMenu;

  ToolBar := TToolBar.Create(Self);
  ToolBar.Parent := Self;
  ToolBar.Align := alTop;
  ToolBar.ShowCaptions := True;
  ToolBar.AutoSize := True;
  ToolButton := TToolButton.Create(ToolBar);
  ToolButton.Parent := ToolBar;
  ToolButton.Caption := 'Hello';
  ToolButton.OnClick := @HelloClick;
  ToolButton := TToolButton.Create(ToolBar);
  ToolButton.Parent := ToolBar;
  ToolButton.Caption := 'About';
  ToolButton.OnClick := @MenuAboutClick;

  Status := TStatusBar.Create(Self);
  Status.Parent := Self;
  Status.Align := alBottom;
  Status.SimplePanel := False;
  for I := 0 to 3 do
    Status.Panels.Add;
  Status.Panels[0].Width := 170;
  Status.Panels[0].Text := 'Widgetset: ' + WidgetsetName;
  Status.Panels[1].Width := 150;
  Status.Panels[1].Text := 'LCL ' + lcl_version;
  Status.Panels[2].Width := 240;
  Status.Panels[2].Text := CompilerText;
  Status.Panels[3].Width := 400;
  Status.Panels[3].Text := Format('%d x %d px, %d dpi',
    [Screen.Width, Screen.Height, Screen.PixelsPerInch]);

  FPages := TPageControl.Create(Self);
  FPages.Parent := Self;
  FPages.Align := alClient;

  BuildInputPage;
  BuildTextPage;
  BuildListsPage;
  BuildGridPage;
  BuildDrawingPage;
  BuildDialogsPage;
  BuildInfoPage;
end;

{ ------------------------------------------------------------ pages }

procedure TStockMainForm.BuildInputPage;
var
  Page: TTabSheet;
  Row: TPanel;
  Edit: TEdit;
  Combo: TComboBox;
  Spin: TSpinEdit;
  Track: TTrackBar;
  Progress: TProgressBar;
  Check: TCheckBox;
  Radio: TRadioGroup;
  Group: TGroupBox;
  Toggle: TToggleBox;
  HelloButton: TButton;
begin
  Page := NewPage('Input');

  Row := AddRow(Page, 'TEdit');
  Edit := TEdit.Create(Self);
  PlaceLeft(Edit, Row, 240);
  Edit.TextHint := 'TextHint goes here';
  Edit.Text := 'Text in a TEdit';

  Row := AddRow(Page, 'Password');
  Edit := TEdit.Create(Self);
  PlaceLeft(Edit, Row, 160);
  Edit.PasswordChar := '*';
  Edit.Text := 'secret';

  Row := AddRow(Page, 'TComboBox');
  Combo := TComboBox.Create(Self);
  PlaceLeft(Combo, Row, 200);
  Combo.Style := csDropDown;
  Combo.Items.Add('csDropDown, item 1');
  Combo.Items.Add('item 2');
  Combo.Items.Add('item 3');
  Combo.ItemIndex := 0;

  Row := AddRow(Page, 'TSpinEdit');
  Spin := TSpinEdit.Create(Self);
  PlaceLeft(Spin, Row, 100);
  Spin.MinValue := 0;
  Spin.MaxValue := 100;
  Spin.Value := 42;

  Row := AddRow(Page, 'TTrackBar', 40);
  Track := TTrackBar.Create(Self);
  PlaceLeft(Track, Row, 260);
  Track.Min := 0;
  Track.Max := 100;
  Track.Position := 60;

  Row := AddRow(Page, 'TProgressBar');
  Progress := TProgressBar.Create(Self);
  PlaceLeft(Progress, Row, 260);
  Progress.Max := 100;
  Progress.Position := 70;

  Row := AddRow(Page, 'TCheckBox');
  Check := TCheckBox.Create(Self);
  PlaceLeft(Check, Row, 200);
  Check.Caption := 'checked by default';
  Check.State := cbChecked;

  Row := AddRow(Page, 'TRadioGroup', 72);
  Radio := TRadioGroup.Create(Self);
  PlaceLeft(Radio, Row, 330);
  Radio.Caption := 'Mode';
  Radio.Columns := 3;
  Radio.Items.Add('Read only');
  Radio.Items.Add('Edit');
  Radio.Items.Add('Admin');
  Radio.ItemIndex := 1;

  Group := TGroupBox.Create(Self);
  Group.Parent := Page;
  Group.Top := (Page.ControlCount + 1) * 100;
  Group.Align := alTop;
  Group.Height := 76;
  Group.Caption := 'TGroupBox with TButton and TToggleBox';
  HelloButton := TButton.Create(Self);
  HelloButton.Caption := 'Click me';
  HelloButton.OnClick := @HelloClick;
  PlaceLeft(HelloButton, Group);
  HelloButton.AutoSize := False;  // gtk3 draws a button wider than it reports
  HelloButton.Width := 110;
  Toggle := TToggleBox.Create(Self);
  Toggle.Caption := 'TToggleBox, on';
  Toggle.Checked := True;
  PlaceLeft(Toggle, Group);
  Toggle.AutoSize := False;     // gtk2/qt5 autosize clips the caption
  Toggle.Width := 140;
end;

procedure TStockMainForm.BuildTextPage;
var
  Page: TTabSheet;
  Bar: TPanel;
begin
  Page := NewPage('Text');
  Bar := AddBar(Page);
  AddButton(Bar, 'Font…', @FontClick);
  FWrap := TCheckBox.Create(Self);
  FWrap.Caption := 'Word wrap';
  FWrap.OnClick := @WrapClick;
  PlaceLeft(FWrap, Bar);

  FMemo := TMemo.Create(Self);
  FMemo.Parent := Page;
  FMemo.Align := alClient;
  FMemo.ScrollBars := ssBoth;
  FMemo.WordWrap := False;
  FMemo.BorderSpacing.Around := 2;
  FMemo.Lines.Text := SampleText;
end;

procedure TStockMainForm.BuildListsPage;
var
  Page: TTabSheet;
  CheckList: TCheckListBox;
  Tree: TTreeView;
  Node, Sub: TTreeNode;
  Popup: TPopupMenu;
  PopupItem: TMenuItem;
  S: string;
  P1, P2: Integer;
  I: Integer;
begin
  Page := NewPage('Lists');

  CheckList := TCheckListBox.Create(Self);
  CheckList.Parent := Page;
  CheckList.Align := alLeft;
  CheckList.Width := 170;
  CheckList.BorderSpacing.Around := 2;
  CheckList.Items.Add('TCheckListBox');
  CheckList.Items.Add('first');
  CheckList.Items.Add('second');
  CheckList.Items.Add('third');
  CheckList.Checked[1] := True;
  CheckList.Checked[2] := True;

  Tree := TTreeView.Create(Self);
  Tree.Parent := Page;
  Tree.Align := alRight;
  Tree.Width := 200;
  Tree.BorderSpacing.Around := 2;
  Tree.ReadOnly := True;
  Node := Tree.Items.AddChild(nil, 'LCL controls');
  Sub := Tree.Items.AddChild(Node, 'StdCtrls');
  Tree.Items.AddChild(Sub, 'TEdit');
  Tree.Items.AddChild(Sub, 'TComboBox');
  Sub := Tree.Items.AddChild(Node, 'ComCtrls');
  Tree.Items.AddChild(Sub, 'TListView');
  Tree.Items.AddChild(Sub, 'TTreeView');
  Sub := Tree.Items.AddChild(Node, 'Grids');
  Tree.Items.AddChild(Sub, 'TStringGrid');
  Tree.FullExpand;

  FList := TListView.Create(Self);
  FList.Parent := Page;
  FList.Align := alClient;
  FList.BorderSpacing.Around := 2;
  FList.ViewStyle := vsReport;
  FList.ReadOnly := True;
  FList.RowSelect := True;
  FList.Columns.Add;
  FList.Columns[0].Caption := 'Component';
  FList.Columns[0].Width := 130;
  FList.Columns.Add;
  FList.Columns[1].Caption := 'Unit';
  FList.Columns[1].Width := 100;
  FList.Columns.Add;
  FList.Columns[2].Caption := 'Drawn by';
  FList.Columns[2].Width := 140;
  for I := Low(ListViewRows) to High(ListViewRows) do
  begin
    S := ListViewRows[I];
    P1 := Pos('|', S);
    P2 := PosEx('|', S, P1 + 1);
    with FList.Items.Add do
    begin
      Caption := Copy(S, 1, P1 - 1);
      SubItems.Add(Copy(S, P1 + 1, P2 - P1 - 1));
      SubItems.Add(Copy(S, P2 + 1, MaxInt));
    end;
  end;
  FList.Selected := FList.Items[0];

  Popup := TPopupMenu.Create(Self);
  PopupItem := TMenuItem.Create(Popup);
  PopupItem.Caption := 'Show selected item';
  PopupItem.OnClick := @ListPopupClick;
  Popup.Items.Add(PopupItem);
  FList.PopupMenu := Popup;
end;

procedure TStockMainForm.BuildGridPage;
var
  Page: TTabSheet;
  Bar: TPanel;
  C, R: Integer;
  S: string;
  P: Integer;
begin
  Page := NewPage('Grid');
  Bar := AddBar(Page);
  AddButton(Bar, 'Add row', @GridAddRowClick);

  FGrid := TStringGrid.Create(Self);
  FGrid.Parent := Page;
  FGrid.Align := alClient;
  FGrid.BorderSpacing.Around := 2;
  FGrid.ColCount := Length(GridHeader);
  FGrid.RowCount := Length(GridRows) + 1;
  FGrid.FixedCols := 1;
  FGrid.FixedRows := 1;
  FGrid.Options := FGrid.Options + [goRowSelect, goColSizing, goThumbTracking];
  FGrid.ColWidths[0] := 150;
  FGrid.ColWidths[1] := 110;
  FGrid.ColWidths[2] := 100;
  FGrid.ColWidths[3] := 320;
  for C := 0 to High(GridHeader) do
    FGrid.Cells[C, 0] := GridHeader[C];
  for R := 0 to High(GridRows) do
  begin
    S := GridRows[R];
    for C := 0 to High(GridHeader) do
    begin
      P := Pos('|', S);
      if P = 0 then
      begin
        FGrid.Cells[C, R + 1] := S;
        S := '';
      end
      else
      begin
        FGrid.Cells[C, R + 1] := Copy(S, 1, P - 1);
        Delete(S, 1, P);
      end;
    end;
  end;
end;

procedure TStockMainForm.BuildDrawingPage;
var
  Page: TTabSheet;
  Bitmap: TBitmap;
  Y: Integer;
begin
  Page := NewPage('Drawing');

  FImage := TImage.Create(Self);
  FImage.Parent := Page;
  FImage.Align := alLeft;
  FImage.Width := 230;
  FImage.Center := True;
  FImage.BorderSpacing.Around := 2;

  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(200, 150);
    for Y := 0 to 149 do
    begin
      Bitmap.Canvas.Pen.Color := TColor((180 shl 16) or (100 shl 8) or (255 - (Y * 255 div 149)));
      Bitmap.Canvas.Line(0, Y, 199, Y);
    end;
    Bitmap.Canvas.Brush.Color := clYellow;
    Bitmap.Canvas.Ellipse(40, 30, 160, 120);
    Bitmap.Canvas.Font.Size := 10;
    Bitmap.Canvas.Font.Color := clBlack;
    Bitmap.Canvas.Brush.Style := bsClear;
    Bitmap.Canvas.TextOut(56, 64, 'TImage bitmap');
    FImage.Picture.Assign(Bitmap);
  finally
    Bitmap.Free;
  end;

  FPaint := TPaintBox.Create(Self);
  FPaint.Parent := Page;
  FPaint.Align := alClient;
  FPaint.BorderSpacing.Around := 2;
  FPaint.OnPaint := @PaintBoxPaint;
end;

procedure TStockMainForm.PaintBoxPaint(Sender: TObject);
var
  C: TCanvas;
  W, H: Integer;
  P: array[0..2] of TPoint;
begin
  C := FPaint.Canvas;
  W := FPaint.Width;
  H := FPaint.Height;
  C.Brush.Color := clWhite;
  C.FillRect(0, 0, W, H);

  C.Pen.Color := clBlack;
  C.Pen.Width := 1;
  C.Brush.Color := clMoneyGreen;
  C.Rectangle(16, 16, 176, 96);
  C.Brush.Color := clSkyBlue;
  C.Ellipse(200, 16, 320, 136);
  C.Brush.Color := clYellow;
  C.Pen.Color := clRed;
  C.Pen.Width := 3;
  C.RoundRect(340, 16, 500, 96, 16, 16);

  P[0].x := 16;  P[0].y := 160;
  P[1].x := 96;  P[1].y := 260;
  P[2].x := 176; P[2].y := 160;
  C.Brush.Color := clFuchsia;
  C.Pen.Color := clPurple;
  C.Pen.Width := 1;
  C.Polygon(P);

  C.Pen.Color := clBlue;
  C.Pen.Width := 2;
  C.MoveTo(200, 160);
  C.LineTo(380, 250);
  C.LineTo(560, 160);
  C.Pen.Color := clBlack;
  C.Pen.Width := 1;
  C.MoveTo(16, 280);
  C.LineTo(W - 16, 280);

  C.Font.Name := 'DejaVu Sans';
  C.Font.Size := 12;
  C.Font.Color := clBlack;
  C.Brush.Style := bsClear;
  C.TextOut(200, 196, 'TPaintBox canvas, ' + C.Font.Name + ' 12 pt, съешь ещё');
  C.TextOut(16, 290, Format('canvas %d x %d px', [W, H]));
  C.Brush.Style := bsSolid;
end;

procedure TStockMainForm.BuildDialogsPage;
var
  Page: TTabSheet;
  Bar: TPanel;
begin
  Page := NewPage('Dialogs');
  Bar := AddBar(Page);
  AddButton(Bar, 'Open…', @OpenDialogClick);
  AddButton(Bar, 'Save…', @SaveDialogClick);
  AddButton(Bar, 'Folder…', @DirectoryDialogClick);
  AddButton(Bar, 'Color…', @ColorDialogClick);
  AddButton(Bar, 'Font…', @FontDialogClick);
  AddButton(Bar, 'Message', @MessageDialogClick);
  AddButton(Bar, 'Input', @InputDialogClick);

  FLog := TMemo.Create(Self);
  FLog.Parent := Page;
  FLog.Align := alClient;
  FLog.ReadOnly := True;
  FLog.ScrollBars := ssVertical;
  FLog.BorderSpacing.Around := 2;
  FLog.Lines.Add('Results of the dialogs above appear here.');
end;

procedure TStockMainForm.BuildInfoPage;
var
  Page: TTabSheet;
  Info: TMemo;
begin
  Page := NewPage('Info');
  Info := TMemo.Create(Self);
  Info.Parent := Page;
  Info.Align := alClient;
  Info.ReadOnly := True;
  Info.ScrollBars := ssVertical;
  Info.BorderSpacing.Around := 2;
  with Info.Lines do
  begin
    Add(Format('Widgetset: %s', [WidgetsetName]));
    Add('LCL version: ' + lcl_version);
    Add(CompilerText);
    Add(Format('Screen: %d x %d px, %d dpi', [Screen.Width, Screen.Height, Screen.PixelsPerInch]));
    Add(Format('Form font: %s %d pt (%d dpi); client %d x %d',
      [Font.Name, Font.Size, Font.PixelsPerInch, ClientWidth, ClientHeight]));
    Add('');
    Add('Every control on the other pages is a stock LCL control drawn by the widgetset itself (or by the LCL, like TStringGrid). No third-party packages are involved.');
  end;
end;

{ ------------------------------------------------------------ events }

procedure TStockMainForm.FormCreate(Sender: TObject);
begin
  BuildChrome;
end;

procedure TStockMainForm.MenuExitClick(Sender: TObject);
begin
  Close;
end;

procedure TStockMainForm.MenuAboutClick(Sender: TObject);
begin
  MessageDlg('Lazarus Build Station stock example' + LineEnding +
    'LCL ' + lcl_version + ', widgetset ' + WidgetsetName + ', ' + CompilerText + '.',
    mtInformation, [mbOK], 0);
end;

procedure TStockMainForm.HelloClick(Sender: TObject);
begin
  ShowMessage('Hello from a stock LCL button (' + WidgetsetName + ' widgetset).');
end;

procedure TStockMainForm.WrapClick(Sender: TObject);
begin
  FMemo.WordWrap := FWrap.Checked;
  if FWrap.Checked then
    FMemo.ScrollBars := ssVertical
  else
    FMemo.ScrollBars := ssBoth;
end;

procedure TStockMainForm.FontClick(Sender: TObject);
var
  D: TFontDialog;
begin
  D := TFontDialog.Create(Self);
  try
    D.Font.Assign(FMemo.Font);
    if D.Execute then
      FMemo.Font.Assign(D.Font);
  finally
    D.Free;
  end;
end;

procedure TStockMainForm.GridAddRowClick(Sender: TObject);
var
  R: Integer;
begin
  R := FGrid.RowCount;
  FGrid.RowCount := R + 1;
  FGrid.Cells[0, R] := Format('Row %d', [R]);
  FGrid.Cells[1, R] := 'added at runtime';
  FGrid.Cells[2, R] := 'LCL';
  FGrid.Cells[3, R] := 'clicked at ' + TimeToStr(Time);
  FGrid.Row := R;
end;

procedure TStockMainForm.ListPopupClick(Sender: TObject);
begin
  if FList.Selected <> nil then
    Log('Popup menu: ' + FList.Selected.Caption)
  else
    Log('Popup menu: nothing selected');
end;

procedure TStockMainForm.OpenDialogClick(Sender: TObject);
var
  D: TOpenDialog;
begin
  D := TOpenDialog.Create(Self);
  try
    D.Filter := 'Pascal sources (*.pas;*.lpr;*.lfm)|*.pas;*.lpr;*.lfm|All files|*';
    D.Options := D.Options + [ofFileMustExist];
    if D.Execute then
      Log('TOpenDialog: ' + D.FileName)
    else
      Log('TOpenDialog: cancelled');
  finally
    D.Free;
  end;
end;

procedure TStockMainForm.SaveDialogClick(Sender: TObject);
var
  D: TSaveDialog;
begin
  D := TSaveDialog.Create(Self);
  try
    D.DefaultExt := 'txt';
    if D.Execute then
      Log('TSaveDialog: ' + D.FileName)
    else
      Log('TSaveDialog: cancelled');
  finally
    D.Free;
  end;
end;

procedure TStockMainForm.DirectoryDialogClick(Sender: TObject);
var
  D: TSelectDirectoryDialog;
begin
  D := TSelectDirectoryDialog.Create(Self);
  try
    if D.Execute then
      Log('TSelectDirectoryDialog: ' + D.FileName)
    else
      Log('TSelectDirectoryDialog: cancelled');
  finally
    D.Free;
  end;
end;

procedure TStockMainForm.ColorDialogClick(Sender: TObject);
var
  D: TColorDialog;
begin
  D := TColorDialog.Create(Self);
  try
    if D.Execute then
      Log('TColorDialog: ' + ColorToString(D.Color))
    else
      Log('TColorDialog: cancelled');
  finally
    D.Free;
  end;
end;

procedure TStockMainForm.FontDialogClick(Sender: TObject);
begin
  with TFontDialog.Create(Self) do
    try
      if Execute then
        Log(Format('TFontDialog: %s %d pt', [Font.Name, Font.Size]))
      else
        Log('TFontDialog: cancelled');
    finally
      Free;
    end;
end;

procedure TStockMainForm.MessageDialogClick(Sender: TObject);
var
  R: Integer;
begin
  R := MessageDlg('A stock MessageDlg with three buttons. Save changes?',
    mtConfirmation, [mbYes, mbNo, mbCancel], 0);
  case R of
    mrYes: Log('MessageDlg: Yes');
    mrNo: Log('MessageDlg: No');
    mrCancel: Log('MessageDlg: Cancel');
  else
    Log('MessageDlg: ' + IntToStr(R));
  end;
end;

procedure TStockMainForm.InputDialogClick(Sender: TObject);
var
  S: string;
begin
  S := 'stock';
  if InputQuery('InputQuery', 'Type something:', S) then
    Log('InputQuery: ' + S)
  else
    Log('InputQuery: cancelled');
end;

end.
