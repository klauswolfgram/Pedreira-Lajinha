#include 'totvs.ch'

/*/{Protheus.doc} User Function APPG006
    Programa para registro dos produtos nos armazens. Deve ser acionado via schedule
    @type  User Function
    @author Klaus Wolfgram
    @since 21/10/2020
    @version 1.0
    /*/
User Function APPG006

    Local aAreaSB1 := SB1->(getArea())
    Local aAreaSB2 := SB2->(getArea())
    Local aAreaNNR := NNR->(getArea())

    SB1->(dbSetOrder(1),dbGoTop())

    While .not. SB1->(eof())

        NNR->(dbSetOrder(1),dbGoTop())

        While .not. NNR->(eof())

            IF .not. SB2->(dbSetOrder(1),dbSeek(NNR->NNR_FILIAL+SB1->B1_COD+NNR->NNR_CODIGO))
                SB2->(reclock("SB2",.T.))
                    SB2->B2_FILIAL  := NNR->NNR_FILIAL
                    SB2->B2_COD     := SB1->B1_COD
                    SB2->B2_LOCAL   := NNR->NNR_CODIGO
                    SB2->B2_LOCALIZ := NNR->NNR_DESCRI
//                  SB2->B2_YNOME   := SB1->B1_DESC
                SB2->(msunlock())  
            EndIF

            NNR->(dbSkip())

        Enddo

        SB1->(dbSkip())

    Enddo

    RestArea(aAreaSB1)
    RestArea(aAreaSB2)
    RestArea(aAreaNNR)
    
Return
