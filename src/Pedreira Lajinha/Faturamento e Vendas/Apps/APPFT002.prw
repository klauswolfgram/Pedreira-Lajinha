#include 'totvs.ch'

/*/{Protheus.doc} User Function APPFT002
    Programa para retornar se o pedido possui algum bloqueio de credito ou de estoque.
    Deve ser utilizado no inicializador dos campos C5_YBLCRED e C5_YBLESTO
    @type  User Function
    @author Klaus
    @since 29/10/2020
    @version 1.0
    @param cOpcao, Caracter, Indica a opcao de consulta, sendo 
        1 -> Cred Tela
        2 -> Cred Browse
        3 -> Estoque Tela
        4 -> Estoque Browse
    @return cRet, Caracter, Indica se esta com bloqueio. S -> Sim; N -> Não
    /*/
User Function APPFT002(cOpcao)

    Local cRet      := 'N'
    Local cPedido   := ''

    Default cOpcao  := ''

    IF valtype(cOpcao) == 'N'
        cOpcao := cValToChar(cOpcao)
    EndIF    

    IF IsInCallStack('U_APPFT001')
        Return 'N'
    EndIF    

    IF Empty(cOpcao)
        Return 'N'
    EndIF    

    IF cOpcao $ ('1/3')
        cPedido     := M->C5_NUM
    Else
        cPedido     := SC5->C5_NUM
    EndIF 

    IF .Not. SC9->(dbSetOrder(1),dbSeek(xFilial('SC9')+cPedido))
        cRet := 'N'
        Return cRet
    EndIF       

    While .Not. SC9->(eof()) .And. SC9->(C9_FILIAL+C9_PEDIDO) == xFilial('SC9')+cPedido

        IF cOpcao $ '1/2'

            IF AllTrim(SC9->C9_BLCRED) $ '01/04/05'
                cRet := 'S'
                Return cRet
            EndIF     

        ElseIF cOpcao $ '3/4'

            IF AllTrim(SC9->C9_BLEST) $ '02/03'
                cRet := 'S'
                Return cRet
            EndIF    

        EndIF    

        SC9->(dbSkip())
    Enddo
    
Return cRet
