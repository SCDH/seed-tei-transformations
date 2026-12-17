<xsl:package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libannot.xsl"
    package-version="1.0.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:annot="http://scdh.wwu.de/transform/annotation#"
    exclude-result-prefixes="#all"
    version="3.1">
    
    <xsl:template name="annot:page" visibility="public">
        <xsl:param name="annotations" as="item()*"/>
        <xsl:map>
            <xsl:map-entry key="'annotationPage'">
                <xsl:map>
                    <xsl:map-entry key="'@context'"
                        >http://www.w3.org/ns/anno.jsonld</xsl:map-entry>
                    <xsl:map-entry key="'type'">AnnotationPage</xsl:map-entry>
                    <xsl:map-entry key="'id'">TODO</xsl:map-entry>
                    <!-- TODO: null -->
                    <xsl:map-entry key="'prev'"/>
                    <xsl:map-entry key="'next'"/>
                    <xsl:map-entry key="'startIndex'" select="0"/>
                    <xsl:map-entry key="'items'">
                        <xsl:sequence select="array { $annotations }"/>
                    </xsl:map-entry>
                </xsl:map>
            </xsl:map-entry>
        </xsl:map>
        
    </xsl:template>
    
</xsl:package>