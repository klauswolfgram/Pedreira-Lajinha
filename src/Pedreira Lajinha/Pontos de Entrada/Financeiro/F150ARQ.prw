#include 'totvs.ch'

/*/
{Protheus.doc} F150ARQ
Ponto de entrada para edicao do nome do arquivo de destino do cnab.
@type  User Function
@author Klaus Wolfgram
@since 14/02/2020
@version 1.0
/*/

User Function F150ARQ

    Local cArquivo  := PARAMIXB   
    Local cSufix    := '01'

    IF SEE->EE_CODIGO == '237' .And. (AllTrim(MV_PAR04) == '.' .Or. Empty(MV_PAR04) .Or. AllTrim(MV_PAR04) == '999999')

        cNomeArq    := "CB" + StrZero(Day(Date()),2) + StrZero(Month(Date()),2) + cSufix + "." + SEE->EE_EXTEN
        cArquivo    := AllTrim(GetMV('MV_LOCENV'))
        cArquivo    := IIF(Substr(cArquivo,Len(cArquivo),1) <> '\',cArquivo + '\',cArquivo) 

        While File(cArquivo+cNomeArq)
            cSufix  := Soma1(cSufix)
            cNomeArq    := "CB" + StrZero(Day(Date()),2) + StrZero(Month(Date()),2) + cSufix + "." + SEE->EE_EXTEN
        Enddo

        cArquivo    := cArquivo + cNomeArq
        MV_PAR09    := 1

    ElseIF SEE->EE_CODIGO == '341' .And. (AllTrim(MV_PAR04) == '.' .Or. Empty(MV_PAR04) .Or. AllTrim(MV_PAR04) == '999999')

        cNomeArq    := "IT" + StrZero(Day(Date()),2) + StrZero(Month(Date()),2) + cSufix + "." + SEE->EE_EXTEN
        cArquivo    := AllTrim(GetMV('MV_LOCENV'))
        cArquivo    := IIF(Substr(cArquivo,Len(cArquivo),1) <> '\',cArquivo + '\',cArquivo) 

        While File(cArquivo+cNomeArq)
            cSufix  := Soma1(cSufix)
            cNomeArq    := "IT" + StrZero(Day(Date()),2) + StrZero(Month(Date()),2) + cSufix + "." + SEE->EE_EXTEN
        Enddo

        cArquivo    := cArquivo + cNomeArq
        MV_PAR09    := 1  

    ElseIF SEE->EE_CODIGO = '104'  .And. (AllTrim(MV_PAR04) == '.' .Or. Empty(MV_PAR04) .Or. AllTrim(MV_PAR04) == '999999')

        cNomeArq    := "CEF" + StrZero(Day(Date()),2) + StrZero(Month(Date()),2) + cSufix //+ "." + SEE->EE_EXTEN
        cNomeArq    := getnome(cNomeArq)
        cNomeArq    := AllTrim(cNomeArq) + '.' + SEE->EE_EXTEN

        cArquivo    := AllTrim(GetMV('MV_LOCENV'))
        cArquivo    := IIF(Substr(cArquivo,Len(cArquivo),1) <> '\',cArquivo + '\',cArquivo) 

        IF File(cArquivo+cNomeArq)
            FErase(cArquivo+cNomeArq)
        EndIF

        cArquivo    := cArquivo + cNomeArq
        MV_PAR09    := 2  

    ElseIF SEE->EE_CODIGO = '756'  .And. (AllTrim(MV_PAR04) == '.' .Or. Empty(MV_PAR04) .Or. AllTrim(MV_PAR04) == '999999')

        cNomeArq    := "SIC" + StrZero(Day(Date()),2) + StrZero(Month(Date()),2) + cSufix + "." + SEE->EE_EXTEN
        cArquivo    := AllTrim(GetMV('MV_LOCENV'))
        cArquivo    := IIF(Substr(cArquivo,Len(cArquivo),1) <> '\',cArquivo + '\',cArquivo) 

        While File(cArquivo+cNomeArq)
            cSufix  := Soma1(cSufix)
            cNomeArq    := "SIC" + StrZero(Day(Date()),2) + StrZero(Month(Date()),2) + cSufix + "." + SEE->EE_EXTEN
        Enddo

        cArquivo    := cArquivo + cNomeArq     
        MV_PAR09    := 2     

    EndIF   
    
Return cArquivo

Static Function getnome(cNomeArq)

    Local cNome:= AllTrim(cNomeArq) + space(20)
    Local oDlg := TDialog():New(001,001,200,350,"Arquivo Remessa",,,,,CLR_BLACK,CLR_WHITE,,,.T.)
    Local oGet := Nil //TGet():New(010,010,{|u|if(Pcount()>0, cNome 	:= u,cNome 	)},oDlg,040,010,,{||.Not. Empty(cNome)},,,,,,.T.,,,,,.T.,,,,,'cNome' ,,,,.T.)
    Local oBtn := Nil //TButton():New(050,010,"Confirmar", oDlg ,{|| IIF(empty(cNome),Nil,oDlg:end())},45,12,,,,.T.,,'Confirmar')

    oGet := TGet():New(010,010,{|u|if(Pcount()>0, cNome 	:= u,cNome 	)},oDlg,040,010,,{||.Not. Empty(cNome)},,,,,,.T.,,,,,.T.,,,,,'cNome' ,,,,.T.)
    oBtn := TButton():New(050,010,"Confirmar", oDlg ,{|| IIF(empty(cNome),Nil,oDlg:end())},45,12,,,,.T.,,'Confirmar')    

    oDlg:lCentered := .T.
    oDlg:Activate()     

Return cNome
