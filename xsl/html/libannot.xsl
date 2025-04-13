<!-- XSLT components for generating an apparatus based on WADM annotations like use in TextAPI

-->
<xsl:package
  name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libannot.xsl"
  package-version="1.0.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:annot="http://scdh.wwu.de/transform/annotation#"
  xmlns:common="http://scdh.wwu.de/transform/common#" xmlns:app="http://scdh.wwu.de/transform/app#"
  exclude-result-prefixes="#all" version="3.0">

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/common/libcommon.xsl"
    package-version="0.1.0">
    <xsl:accept component="function" names="common:generate-id#1" visibility="private"/>
  </xsl:use-package>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libapp2.xsl"
    package-version="1.0.0">
    <xsl:accept component="template" names="app:apparatus-entry" visibility="private"/>
  </xsl:use-package>

  <!-- whether to wrap text nodes -->
  <xsl:param name="annot:wrap-text" as="xs:boolean" select="false()"/>

  <!-- a common css class for the span carrying a wrap text node -->
  <xsl:param name="annot:wrapper-class" as="xs:string" select="'source-text'"/>

  <!-- named template for wrapping text nodes into <span class="..." id="...">the text node</span> -->
  <xsl:template name="annot:text-node" visibility="final">
    <xsl:context-item as="text()" use="required"/>
    <xsl:choose>
      <xsl:when test="$annot:wrap-text">
        <xsl:variable name="id" as="xs:string" select="common:generate-id(.)"/>
        <span>
          <xsl:attribute name="class" select="string-join(($annot:wrapper-class, $id), ' ')"/>
          <xsl:attribute name="id" select="$id || '-wrapper'"/>
          <xsl:copy-of select="."/>
        </span>
      </xsl:when>
      <xsl:otherwise>
        <xsl:copy-of select="."/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>


  <!-- Generate WADM a annotation page with annotations from the apparatus
    where the annotation body represents an apparatus entry
    and where the target has a selector to the text
    This is can be used for generating TextAPI data.

    This produce JSON-LD like specified as AnnotationPage in
    https://textapi.sub.uni-goettingen.de/page/annotation_specs/#annotation-page

    This function takes a entries-map as first parameter, of type like produced
    by seed:note-based-apparatus-nodes-map#2.

    This function is a higher order function. The second parameter
    is a function that creates a selector from
    a nested map(*) from seed:note-based-apparatus-nodes-map#2.
    You can, e.g., pass in annot:css-selector-by-class#1 for making CssSelectors.
  -->
  <xsl:function name="annot:apparatus-page" as="map(*)" visibility="final">
    <xsl:param name="entries-map" as="map(xs:string, map(*))"/>
    <xsl:param name="selector-fun" as="function (map(*)) as map(xs:string, item()*)"/>
    <!-- generate a sequence of annotation objects first -->
    <xsl:variable name="annotations" as="map(*)*">
      <xsl:for-each select="map:keys($entries-map)">
        <xsl:variable name="key" as="xs:string" select="."/>
        <xsl:variable name="entries" as="map(*)" select="map:get($entries-map, $key)"/>
        <xsl:variable name="body">
          <xsl:call-template name="app:apparatus-entry">
            <xsl:with-param name="entries" select="map:get($entries, 'entries')"/>
          </xsl:call-template>
        </xsl:variable>
        <xsl:map>
          <xsl:map-entry key="'type'">Annotation</xsl:map-entry>
          <xsl:map-entry key="'id'" select="$key"/>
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
                <xsl:sequence select="$selector-fun($entries)"/>
              </xsl:map-entry>
            </xsl:map>
          </xsl:map-entry>
        </xsl:map>
      </xsl:for-each>
    </xsl:variable>
    <!-- generate the map to be returned and put the annotations in there -->
    <xsl:map>
      <xsl:map-entry key="'annotationPage'">
        <xsl:map>
          <xsl:map-entry key="'@context'">http://www.w3.org/ns/anno.jsonld</xsl:map-entry>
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
  </xsl:function>

  <!-- make a CssSelector for a given map(*) entry from map(xs:string, map(*))
    This function can be used as the second argument to annot:annotation-page#2.
  -->
  <xsl:function name="annot:css-selector-by-class" as="map(xs:string, item()*)" visibility="final">
    <xsl:param name="entries" as="map(*)"/>
    <xsl:map>
      <xsl:map-entry key="'type'">CssSelector</xsl:map-entry>
      <xsl:map-entry key="'value'"
        select="(map:get($entries, 'entries')[1] => map:get('lemma-text-nodes')) ! common:generate-id(.) ! concat('.', .) => string-join(', ')"
      />
    </xsl:map>
  </xsl:function>

  <!-- make a CssSelector for a given map(*) entry from map(xs:string, map(*))
    This function can be used as the second argument to annot:annotation-page#2.
  -->
  <xsl:function name="annot:css-selector-by-id" as="map(xs:string, item()*)" visibility="final">
    <xsl:param name="entries" as="map(*)"/>
    <xsl:map>
      <xsl:map-entry key="'type'">CssSelector</xsl:map-entry>
      <xsl:map-entry key="'value'"
        select="(map:get($entries, 'entries')[1] => map:get('lemma-text-nodes')) ! common:generate-id(.) ! concat('#', ., '-wrapper') => string-join(', ')"
      />
    </xsl:map>
  </xsl:function>

</xsl:package>
