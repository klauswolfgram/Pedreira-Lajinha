#include 'totvs.ch'

/*/
{Protheus.doc} APPG001
Funcao para acionamento de gatilho para geracao de codigo de produto. Essa funcao deve ser acionada por gatilho no preenchimento 
do campo B1_GRUPO. 
Consulta o grupo do produto na tabela SBM, verifica o sequencial disponíve, incrementa e concatena o codigo do grupo mais o sequencial
para preencher o codigo do produto.
@type  User Function
@author Klaus Wolfgram
@since 22/09/2020
@version 1.0
/*/

User Function APPG001

    Local cCodigo := ''  

    IF Empty(M->B1_GRUPO)
        Return cCodigo
    EndIF

    IF .Not. SBM->(dbSetOrder(1),dbSeek(xFilial('SBM')+M->B1_GRUPO))
        Return cCodigo
    EndIF

    cCodigo := SBM->BM_YSEQSB1
    cCodigo := IIF(Empty(cCodigo),'0001',StrZero(Val(cCodigo) + 1,4))
    SBM->(reclock('SBM',.F.),BM_YSEQSB1 := cCodigo,msunlock())
    cCodigo := AllTrim(SBM->BM_GRUPO) + cCodigo     
    
Return cCodigo
