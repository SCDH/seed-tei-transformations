<xsl:package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libannot.xsl"
    package-version="1.0.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    xmlns:annot="http://scdh.wwu.de/transform/annotation#" exclude-result-prefixes="#all"
    version="3.1">

    <xsl:variable name="annot:context" select="'http://www.w3.org/ns/anno.jsonld'"
        visibility="public"/>

    <xsl:variable name="annot:content-type" as="xs:string"
        select="'application/ld+json;profile=''http://www.w3.org/ns/anno.jsonl'''"/>

    <xsl:variable name="annot:source" as="xs:string" select="'TODO'" visibility="public"/>

    <xsl:function name="annot:annotation" as="map(*)" visibility="final">
        <xsl:param name="id" as="xs:string"/>
        <xsl:param name="body" as="item()*"/>
        <xsl:param name="selector" as="xs:string"/>
        <xsl:map>
            <xsl:map-entry key="'type'">Annotation</xsl:map-entry>
            <xsl:map-entry key="'id'" select="$annot:source || '#' || $id"/>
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
                    <xsl:map-entry key="'source'" select="$annot:source"/>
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
        <xsl:param name="class" as="xs:string?"/>
        <xsl:map>
            <xsl:map-entry key="'@context'" select="$annot:context"/>
            <xsl:map-entry key="'type'">
                <xsl:choose>
                    <xsl:when test="$type">
                        <xsl:sequence select="array { 'AnnotationCollection', $type }"/>
                    </xsl:when>
                    <xsl:otherwise>AnnotationCollection</xsl:otherwise>
                </xsl:choose>
            </xsl:map-entry>
            <xsl:map-entry key="'id'" select="$id"/>
            <xsl:if test="not(empty($label)) and map:size($label) > 0">
                <xsl:map-entry key="'label'" select="$label"/>
            </xsl:if>
            <xsl:if test="$class">
                <xsl:map-entry key="'collectionClass'" select="$class"/>
            </xsl:if>
            <xsl:map-entry key="'total'" select="count($annotations)"/>
            <xsl:map-entry key="'first'">
                <xsl:map>
                    <xsl:map-entry key="'id'" select="$id || '-1'"/>
                    <xsl:map-entry key="'type'" select="'AnnotationPage'"/>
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
        <xsl:param name="class" as="xs:string?" select="()"/>
        <script type="{$annot:content-type}">
            <xsl:sequence
                select="serialize(annot:page($id, $annotations, $type, $label, $class), map {'method': 'json', 'indent': true()})"
            />
        </script>
    </xsl:template>


</xsl:package>
