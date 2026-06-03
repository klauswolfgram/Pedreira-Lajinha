#include 'totvs.ch'

/*/{Protheus.doc} User Function MA410MNU
    Ponto de entrada para adicao de itens na tela do pedido de vendas.
    @type  User Function
    @author Klaus Wolfgram
    @since 29/10/2020
    @version 1.0
    /*/
User Function MA410MNU
    cCapPeso := 'custom.pedreira.lajinha.faturamento.U_LerPesoDLL()'
    aadd(aRotina,{"NFE Sefaz"       ,"SPEDNFE"	                ,0,4,20, NIL})		//"NFE Sefaz")
    aAdd(aRotina,{"Imprimir Pedido" ,"U_IMPFT006(SC5->C5_NUM)"  ,0,4,20, NIL})      //-- Imprimir ticket de pesagem do pedido
    aadd(aRotina,{"Capturar peso"   ,cCapPeso	                ,0,4,20, NIL})		//"NFE Sefaz")
Return
