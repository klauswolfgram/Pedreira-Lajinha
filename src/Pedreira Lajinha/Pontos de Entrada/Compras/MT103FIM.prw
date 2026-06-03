#include 'totvs.ch'

/*/{Protheus.doc} User Function MT103FIM
    Ponto de entrada executado apos a gravacao da nota fiscal de entrada.
    @type  User Function
    @author Klaus Wolfgram
    @since 18/12/2020
    @version 1.0
    /*/
User Function MT103FIM

    Local nOpcao := PARAMIXB[1]
    Local nConf  := PARAMIXB[2]

    //-- Atualiza os itens da nota de entrada com a conta contabil informada no cadastro de TES
    IF (nOpcao = 3 .Or. nOpcao = 4) .And. nConf = 1
        MsAguarde({|| updctb()},'Atualizando contas contabeis','Aguarde...')
    EndIF    
    
Return

//-- Programa para atualizacao de contas contabeis nos itens da nota de entrada de acordo com o que for informado nos TES
Static Function updctb

    Local aAreaSD1 := SD1->(getarea())
    Local aAreaSF1 := SF1->(getarea())

    SD1->(dbSetOrder(1),dbSeek(SF1->(F1_FILIAL+F1_DOC)))

    While SD1->(D1_FILIAL+D1_DOC) == SF1->(F1_FILIAL+F1_DOC) .And. .Not. SD1->(eof())

        IF SF4->(dbSetOrder(1),dbSeek(xFilial('SF4',SF1->F1_FILIAL)+SD1->D1_TES))
            SD1->(reclock('SD1',.F.),D1_CC := IIF(Empty(D1_CC),SF4->F4_YCONTA,D1_CC),msunlock())
        EndIF

        SD1->(dbSkip())
        
    Enddo

    Restarea(aAreaSD1)
    Restarea(aAreaSF1)

Return
