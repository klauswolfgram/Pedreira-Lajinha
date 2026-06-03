#include "Protheus.ch"

/*/{Protheus.doc} GP670ARR
    Esse Ponto de entrada deve ser utilizado para adicionar, na integração do titulo, campos criados pelo usuário ou que não sejam tratados no de/para na integração do título no padrão.
    O PE somente será executado quando estiver sendo efetuada a integração do titulo, e caso isso não ocorra, será apresentado log com os títulos não integrados.
    @type  Function
    @author Bernard Mariano
    @since 31/03/2025
    @version 1.0
    @see https://centraldeatendimento.totvs.com/hc/pt-br/articles/17185007211671-RH-Linha-Protheus-GPE-Funcionalidade-do-ponto-de-entrada-GP670ARR
    /*/

User Function GP670ARR()
    Local aRet := {}
    //aadd(aRet,{"E2_HIST",RC1->RC1_DESCRI,NIL})
    aadd(aRet,{"E2_CCUSTO",RC1->RC1_CC,NIL})
Return aRet
