#include 'totvs.ch'

/*/{Protheus.doc} User Function APPG007
    Programa para descompactar arquivo zip e extrair arquivos xml de nota fiscal eletronica para importacao pelo importador de xml do protheus.
    @type  User Function
    @author Klaus Wolfgram
    @since 28/10/2020
    @version 1.0
    /*/
User Function APPG007

    Local aFiles    := ''//TFileDialog("All files (*.*) ",'Selecao de Arquivos',,'C:\Temp\', .F., GETF_MULTISELECT )
    Local cDestino  := '\_zipnotas\zip\'//TFileDialog("All (*)",'Arquivos',0,"C:\Temp\",.F.,GETF_RETDIRECTORY)
    Local cArquivo  := ''
    Local cExtensao := ''
    Local x

    cFiles          := cGetFile( '*.gz|*.gz' , 'Compactados (GZ)', 1, 'C:\', .F., nOR( GETF_LOCALHARD,GETF_RETDIRECTORY),.T., .T. )
    aFiles          := directory(IIF(Substr(cFiles,Len(cFiles),1) = '\',cFiles + '*.gz',cFiles + '\*.gz'))    
    
    aAux            := {}
    
    For x := 1 To Len(aFiles)
        aadd(aAux,cFiles + aFiles[x,1])
    Next

    aFiles          := aClone(aAux) 

    IF .Not. existDir(cDestino)
        makeDir(cDestino)
    EndIF

    For x := 1 To Len(aFiles)
        
        IF file(aFiles[x])
            cpyT2S(aFiles[x],cDestino)
            fErase(aFiles[x])
        EndIF

    Next

    aFiles := directory(StrTran(cDestino,'\','/') + "*.*",,,.F.)

    IF len(aFiles) = 0
        Return
    EndIF    

    IF ValType(aFiles[1]) == 'C'
        aFiles := {aFiles}
    EndIF    

    cDestino := '\_zipnotas\xml\'

    IF .Not. existDir(cDestino)
        makeDir(cDestino)
    EndIF    

    For x := 1 To Len(aFiles)

        cArquivo    := '\_zipnotas\zip\' + aFiles[x,1]
        cExtensao   := Lower(Substr(cArquivo,RAT('.',cArquivo) + 1))
        cNome       := Lower(Substr(cArquivo,RAT('\',cArquivo) + 1))

        IF cExtensao = 'zip'
            fUnzip(cArquivo,cDestino)
        ElseIF cExtensao = 'gz'
            gzDecomp(cArquivo,cDestino)
        ElseIF cExtensao = 'mzp'
            msDecomp(cArquivo,cDestino)
        ElseIF cExtensao = 'tar'
            tarDecomp(cArquivo,cDestino)        
        EndIF

        IF .Not. existDir('\_zipnotas\extraidos\')
            makeDir('\_zipnotas\extraidos\')
        EndIF    

        fRename(cArquivo,'\_zipnotas\extraidos\' + cNome)
        fErase(cArquivo)

    Next 

    aFiles := directory(StrTran(cDestino,'\','/') + "*.*",,,.F.)

    IF len(aFiles) = 0
        Return
    EndIF    

    IF valType(aFiles[1]) == 'C'
        aFiles := {aFiles}
    EndIF    

    For x := 1 To Len(aFiles)

        cArquivo := aFiles[x,1]

        IF .Not. '.xml' $ cArquivo
            FRename('\_zipnotas\xml\' + cArquivo,'\_zipnotas\xml\' + cArquivo + '.xml') 
        EndIF   

    Next   

    cDestino := '\_zipnotas\xml\'

    //-- Valida os arquivos e copia para o diretório de importacao
    U_GETXMLNFE(cDestino)

    //-- Deleta todos os arquivos que restarem nas pastas
    aFiles := directory(strtran(cDestino,'\','/') + "*.*",,,.F.)

    For x := 1 To Len(aFiles)

        cArquivo := aFiles[x,1]

        IF file(cDestino + cArquivo)
            fErase(cDestino + cArquivo)
        EndIF    

    Next

    msgInfo('OK')

Return
