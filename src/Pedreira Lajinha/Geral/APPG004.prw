#include 'totvs.ch'

/*/{Protheus.doc}  APPG004
    Gatilho para preenchimento do codigo do municipio no IBGE
    @type  User Function
    @author Klaus Wolfgram
    @since 23/09/2020
    @version 1.0    
    @param cTabela, Character, Indica o tipo de cadastro para execucao da consulta.
    @return cCodigo, Character, Codigo do municipio no IBGE
    /*/
User Function APPG004(cTabela)

    Local cCodigo   := ''
    Local cAliasSQL := ''
    Local cSQL      := ''

    Default cTabela := ''

    IF Empty(cTabela)
        Return cCodigo
    EndIF     

    cSQL := " * FROM " + RetSQLName("CC2") + " CC2"
    cSQL += CRLF + "WHERE D_E_L_E_T_ = '' "
    cSQL += CRLF + "AND CC2_FILIAL = '" + xFilial('CC2') + "' "

    IF cTabela == 'SA1'
        cSQL += CRLF + "AND CC2_EST = '" + AllTrim(M->A1_EST) + "' "
        cSQL += CRLF + "AND CC2_MUN = '" + AllTrim(M->A1_MUN) + "' "
    ElseIF cTabela == 'SA2'
        cSQL += CRLF + "AND CC2_EST = '" + AllTrim(M->A2_EST) + "' "
        cSQL += CRLF + "AND CC2_MUN = '" + AllTrim(M->A2_MUN) + "' "
    EndIF

    cSQL := "%" + cSQL + "%"

    cAliasSQL := getNextAlias()

    BeginSQL Alias cAliasSQL
        SELECT %Exp:cSQL% 
    EndSQL

    (cAliasSQL)->(dbEval({|| cCodigo := CC2_CODMUN}))   
    
Return cCodigo
