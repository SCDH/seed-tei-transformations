<xsl:package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libannot.xsl"
    package-version="1.0.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    xmlns:annot="http://scdh.wwu.de/transform/annotation#" exclude-result-prefixes="#all"
    version="3.1">

    <xsl:function name="annot:annotation" as="map(*)" visibility="final">
        <xsl:param name="id" as="xs:string"/>
        <xsl:param name="body" as="item()*"/>
        <xsl:param name="selector" as="xs:string"/>
        <xsl:map>
            <xsl:map-entry key="'type'">Annotation</xsl:map-entry>
            <xsl:map-entry key="'id'" select="$id"/>
            <xsl:map-entry key="'body'">
                <xsl:map>
                    <xsl:map-entry key="'type'">TextualBody</xsl:map-entry>
                    <xsl:map-entry key="'format'">text/html</xsl:map-entry>
                    <xsl:map-entry key="'value'" select="serialize($body)"/>
                </xsl:map>
            </xsl:map-entry>
            <xsl:map-entry key="'target'">
                <xsl:map>
                    <xsl:map-entry key="'format'">text/html</xsl:map-entry>
                    <xsl:map-entry key="'source'">TODO</xsl:map-entry>
                    <xsl:map-entry key="'selector'">
                        <xsl:map>
                            <xsl:map-entry key="'type'">CssSelector</xsl:map-entry>
                            <xsl:map-entry key="'value'" select="$selector"/>
                        </xsl:map>
                    </xsl:map-entry>
                </xsl:map>
            </xsl:map-entry>
        </xsl:map>
    </xsl:function>

    <xsl:function name="annot:page" visibility="public">
        <xsl:param name="id" as="xs:string"/>
        <xsl:param name="annotations" as="map(*)*"/>
        <xsl:param name="type" as="xs:string*"/>
        <xsl:param name="label" as="map(*)?"/>
        <xsl:map>
            <xsl:map-entry key="'annotationPage'">
                <xsl:map>
                    <xsl:map-entry key="'@context'">http://www.w3.org/ns/anno.jsonld</xsl:map-entry>
                    <xsl:map-entry key="'type'">
                        <xsl:choose>
                            <xsl:when test="$type">
                                <xsl:sequence select="array { 'AnnotationPage', $type }"/>
                            </xsl:when>
                            <xsl:otherwise>AnnotationPage</xsl:otherwise>
                        </xsl:choose>
                    </xsl:map-entry>
                    <xsl:map-entry key="'id'" select="$id"/>
                    <xsl:if test="not(empty($label)) and map:size($label) > 0">
                        <xsl:map-entry key="'label'" select="$label"/>
                    </xsl:if>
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
    </xsl:function>

    <xsl:template name="annot:script" visibility="final">
        <xsl:param name="id" as="xs:string" required="true"/>
        <xsl:param name="annotations" as="map(*)*" required="true"/>
        <xsl:param name="type" as="xs:string*" select="()"/>
        <xsl:param name="label" as="map(*)" select="map {}"/>
        <script type="application/ld+json">
            <xsl:sequence
                select="serialize(annot:page($id, $annotations, $type, $label), map {'method': 'json', 'indent': true()})"
            />
        </script>
    </xsl:template>


</xsl:package>
