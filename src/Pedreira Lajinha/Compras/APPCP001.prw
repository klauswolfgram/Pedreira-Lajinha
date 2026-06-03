#include 'totvs.ch'

/*/{Protheus.doc} User Function APPCP001
    Retorna a descricao do produto na tela de atualizacao de cotacoes. 
    Acionada a partir do inicializador padrao do campo C8_YDESCR.
    @type User Function
    @author Klaus Wolfgram
    @since 29/01/2021
    @version 1.0
    /*/
User Function APPCP001()

    Local cPrd := ''
    
    IF Type('aCols') <> 'A'
        Return ''
    EndIF
    
    cPrd := aCols[Len(aCols),4]
    SB1->(dbSetOrder(1),dbSeek(xFilial('SB1')+cPrd))
    
Return SB1->B1_DESC
