#include 'totvs.ch'

/*/{Protheus.doc} User Function MDEMenu
    Ponto de entrada para adicionar itens ao menu da rotina de manifesto do destinatario.
    @type  User Function
    @author Klaus Wolfgram
    @since 29/10/2020
    @version 1.0
    @return aRotina, Array, Array com os novos itens do menu.
    /*/
User Function MDEMenu

    Local aRotina := PARAMIXB[1]

    aadd(aRotina,{ "Copiar para Importador XML"   ,	"U_APPG007()" 	                                ,0,2,0,.F.}) //Exportar Zip)
    aadd(aRotina,{ "Copiar para Importador XML V2",	"custom.sigacom.mde.U_GETXML(C00->C00_CHVNFE)" 	,0,2,0,.F.})
    
Return aRotina
