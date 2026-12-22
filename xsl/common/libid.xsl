<!-- XSLT components for making deterministic IDs for a node.
  
This package provides in its public API:
- seed:deterministic-id#1
- seed:generated-id-to-deterministic#2

Provided that the document does not change:
The IDs are stable from run to run - as opposed to fn:generate-id() which guaranties unique IDs
for calls on the same node only in the current runtime.

There are different implementations available, which can be choosen by the static parameter
`seed:deterministic-id-implementation`:

- seed:build-deterministic-id-map: suitable only for a single document.
- seed:build-deterministic-id-map-with-doc-prefix: suitable for multiple documents

The complexity of these functions depends on the complexity of the implementation of generate-id().
It is O(1) and so are the above functions for documents in Saxonica's TinyTree.

Complexity is also determined by the support of xsl:function/@cache=true of the used XSLT processor.
-->
<xsl:package
  name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/common/libid.xsl"
  package-version="1.0.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:seed="http://scdh.wwu.de/transform/seed#" exclude-result-prefixes="#all" version="3.1">

  <xsl:param name="seed:deterministic-id-implementation" as="xs:string"
    select="'seed:build-deterministic-id-map-with-doc-prefix'" static="true"/>

  <xsl:variable name="map-implementation" as="function (node()) as map(xs:string, xs:string)"
    select="function-lookup(xs:QName($seed:deterministic-id-implementation), 1)"/>


  <!-- returns the assigned @xml:id or a deterministic ID of a node -->
  <xsl:function name="seed:get-id" as="xs:string" visibility="final">
    <xsl:param name="context" as="node()"/>
    <xsl:choose>
      <xsl:when test="$context/@xml:id">
        <xsl:value-of select="$context/@xml:id"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="seed:deterministic-id($context)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>


  <!-- returns a deterministic ID for a node -->
  <xsl:function name="seed:deterministic-id" as="xs:string" visibility="final">
    <xsl:param name="context" as="node()"/>
    <xsl:value-of select="root($context) => $map-implementation() => map:get(generate-id($context))"
    />
  </xsl:function>

  <!-- returns a deterministic ID for a given ID generated with generate-id() and a context -->
  <xsl:function name="seed:generated-id-to-deterministic" as="xs:string" visibility="final">
    <xsl:param name="id" as="xs:string"/>
    <xsl:param name="context" as="node()"/>
    <xsl:value-of select="root($context) => $map-implementation() => map:get($id)"/>
  </xsl:function>


  <!-- A cached function providing a mapping of IDs from generate-id() to deterministic IDs.
    Caching this function is key to making a map that does not require a global context item. 
  -->
  <xsl:function name="seed:build-deterministic-id-map" as="map(xs:string, xs:string)"
    visibility="private" cache="yes">
    <xsl:param name="root-context" as="node()"/>
    <xsl:message use-when="system-property('debug') eq 'true'">
      <xsl:text>building deterministic ID map on '</xsl:text>
      <xsl:value-of select="name($root-context)"/>
      <xsl:text>' root of </xsl:text>
      <xsl:value-of select="base-uri($root-context)"/>
    </xsl:message>
    <xsl:map>
      <xsl:for-each select="$root-context/descendant-or-self::node()">
        <xsl:map-entry key="generate-id(.)" select="'n' || position()"/>
      </xsl:for-each>
    </xsl:map>
  </xsl:function>


  <!-- implementation with deterministic doc prefix suitable when loading documents with doc() -->
  <xsl:function name="seed:build-deterministic-id-map-with-doc-prefix"
    as="map(xs:string, xs:string)" visibility="private" cache="yes">
    <xsl:param name="root-context" as="node()"/>
    <xsl:message use-when="system-property('debug') eq 'true'">
      <xsl:text>building deterministic ID map on '</xsl:text>
      <xsl:value-of select="name($root-context)"/>
      <xsl:text>' root of </xsl:text>
      <xsl:value-of select="base-uri($root-context)"/>
    </xsl:message>
    <xsl:variable name="doc-prefix" as="xs:string" select="seed:doc-prefix($root-context)"/>
    <xsl:map>
      <xsl:for-each select="$root-context/descendant-or-self::node()">
        <xsl:map-entry key="generate-id(.)" select="$doc-prefix || position()"/>
      </xsl:for-each>
    </xsl:map>
  </xsl:function>

  <!-- generates a deterministic dokument prefix from the document URI -->
  <xsl:function name="seed:doc-prefix" as="xs:string" cache="yes" visibility="private">
    <xsl:param name="doc-root" as="node()"/>
    <xsl:variable name="uri" as="xs:string" select="string(document-uri($doc-root))"/>
    <xsl:choose>
      <xsl:when test="$uri != ''">
        <!-- deterministic hash (FNV-1a 32-bit similar) over the URI's codepoints -->
        <xsl:variable name="hash" as="xs:integer" select="
          fold-left(
          string-to-codepoints($uri),
          2166136261,
          function($acc, $cp) { (($acc * 16777619) + $cp) mod 4294967296 }
          )"/>
        <xsl:sequence select="'d' || $hash || '-'"/>
      </xsl:when>
      <!-- fallback for temporary trees -->
      <xsl:otherwise>
        <xsl:sequence select="'tmp-'"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

</xsl:package>
