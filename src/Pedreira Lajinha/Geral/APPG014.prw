#include 'totvs.ch'

/*/{Protheus.doc} User Function APPG014
    Programa para limpeza de dados de importacao de xml
    @type  User Function
    @author Klaus Wolfgram
    @since 06/03/2021
    @version 1.0
    /*/

User Function APPG014

    IF .not. MsgYesNo('Confirma a limpeza dos dados de xml de notas fiscais?','Importador de XML')
        Return
    EndIF

    msAguarde({|| appg014()},'Executando a limpeza','Aguarde...')
    
Return

Static Function appg014

    Local cSQL  := "DELETE CKOCOL"
    Local x     := 0
    
    IF TCSQLExec(cSQL) < 0
        msgStop(TCSQLError(),'ERRO CKOCOL')
    EndIF

    cSQL := "UPDATE " + RetSQLName('SDS') + " SET D_E_L_E_T_ = '*', R_E_C_D_E_L_ = R_E_C_N_O_ WHERE D_E_L_E_T_ = '' "

    IF TCSQLExec(cSQL) < 0
        msgStop(TCSQLError(),'ERRO SDS')
    EndIF 

    cSQL := "UPDATE " + RetSQLName('SDT') + " SET D_E_L_E_T_ = '*', R_E_C_D_E_L_ = R_E_C_N_O_ WHERE D_E_L_E_T_ = '' "

    IF TCSQLExec(cSQL) < 0
        msgStop(TCSQLError(),'ERRO SDT')
    EndIF     

    xDir := Directory('\importador_xml\lidos\*.*')

    IF ValType(xDir) == 'A'  
        For x := 1 To Len(xDir)
            IF ferase('\importador_xml\lidos\'+ xDir[x,1]) < 0
                IF MsgYesNo('Falha na delecao do arquivo. Deseja abortar a operacao?')
                    Return
                EndIF    
            EndIF
        Next 
    EndIF

    xDir := Directory('\_zipnotas\extraidos\*.*')

    IF ValType(xDir) == 'A'  
        For x := 1 To Len(xDir)
            IF ferase('\_zipnotas\extraidos\' + xDir[x,1]) < 0
                IF MsgYesNo('Falha na delecao do arquivo. Deseja abortar a operacao?')
                    Return
                EndIF    
            EndIF
        Next 
    EndIF

    xDir := Directory('\_zipnotas\zip\*.*')

    IF ValType(xDir) == 'A'  
        For x := 1 To Len(xDir)
            IF ferase('\_zipnotas\zip\' + xDir[x,1]) < 0
                IF MsgYesNo('Falha na delecao do arquivo. Deseja abortar a operacao?')
                    Return
                EndIF    
            EndIF
        Next 
    EndIF        

    msginfo('Ok','Fim')

Return
