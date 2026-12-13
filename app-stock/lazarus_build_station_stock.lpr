program lazarus_build_station_stock;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}{$IFDEF UseCThreads}cthreads,{$ENDIF}{$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, StockMain;

{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Initialize;
  Application.CreateForm(TStockMainForm, StockMainForm);
  Application.Run;
end.
