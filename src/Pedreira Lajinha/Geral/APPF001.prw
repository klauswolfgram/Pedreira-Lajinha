#include 'totvs.ch'


/*/{Protheus.doc} User Function APPF001
    Funcao para filtro na consulta padrao de bancos.
    Deve exibir o banco CX1 apenas para Administrador, caio, consultores totvs
    @type User Function
    @author Klaus Wolfgram
    @since 28/01/2021
    @version 1.0
    /*/
User Function APPF001

    IF SA6->A6_COD <> 'CX1'
        Return .T.
    EndIF

    IF AllTrim(RetCodUsr()) $ '000000,000005,000006,000007'
        Return .T.
    EndIF    
    
Return .F.
