#include 'totvs.ch'

/*/{Protheus.doc} M410FSQL
    Ponto de entrada para adicao de filtro por consulta SQL na listagem de dados do browse do programa de pedidos de vendas (MATA410)
    @type  User Function 
    @author Klaus Wolfgram
    @since 21/07/2022
    @version 1.0
    /*/
User Function M410FSQL

    cSQL := ''

    IF FWisInCallStack("U_KAPP012B") .or. FWisInCallStack('U_APPFT003')
        cSQL := "C5_NUM = '" + SZ3->Z3_PEDIDO + "' "
    EndIF
    
Return cSQL
