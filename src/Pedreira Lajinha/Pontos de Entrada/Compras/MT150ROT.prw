#include 'totvs.ch'

/*/{Protheus.doc} User Function MT150ROT
    Ponto de entrada inclusao de itens no menu da rotina de atualizacao de cotacao de compras.
    @type  User Function
    @author Klaus Wolfgram
    @since 09/10/2020
    @version 1.0
    @return aRotina, Array, Array com a estrutura do novo menu atualizado.
    /*/
User Function MT150ROT

    Local aRotina := PARAMIXB

    aadd(aRotina,{'Imprimir',"U_MATR150(SC8->C8_NUM)",0,6,0,Nil})
    
Return aRotina
